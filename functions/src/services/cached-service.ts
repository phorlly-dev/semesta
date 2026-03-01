import * as exp from "express";
import * as http from "firebase-functions/https";
import IFirebaseService from "./firebase-service";
import { TDoc, TQuery } from "../types/type";
import { AuthData } from "firebase-functions/tasks";
import * as fs from "firebase-functions/v2/firestore";
import { FieldPath, FieldValue } from "firebase-admin/firestore";
import { IProps } from "../types/def";
import { algoliasearch } from "algoliasearch";
import { Cud } from "../types/enum";

abstract class ICachedService extends IFirebaseService {
    protected now$ = new Date();
    protected did$ = FieldPath.documentId();
    protected add$ = FieldValue.increment(1);
    protected sub$ = FieldValue.increment(-1);
    protected today$ = this.now$.toLocaleDateString("en-CA");
    protected find$ = algoliasearch("ZI4P5X10V8", "05db9c80fe857c3236314215855646a2");

    protected ago$ = (day: number = 3) => {
        const time_ago = new Date(this.now$);
        time_ago.setDate(time_ago.getDate() - day);

        return time_ago.toLocaleDateString("en-CA");
    };

    protected check$ = (type: Cud) => {
        let { c, u, d } = { c: false, u: false, d: false };
        switch (type) {
            case Cud.create:
                c = true;
                break;

            case Cud.update:
                u = true;
                break;

            case Cud.delete:
                d = true;
                break;
        }

        return { c, u, d };
    };

    protected clearIf$ = async (oldValue?: string, newValue?: string) => {
        if (oldValue && oldValue !== newValue) await this.clearCache$(oldValue);
        return;
    };

    protected clearElse$ = async (value?: string) => {
        if (value) await this.clearCache$(value);
        return;
    };

    protected ask$ = <T = any, R = any | Promise<any>>(fn: (auth?: AuthData, data?: any) => R) => {
        return http.onCall<T, R>({ consumeAppCheckToken: true }, (req) => {
            return fn(req.auth, req.data);
        });
    };

    protected send$ = (fn: (req: exp.Request, res: exp.Response) => Promise<void>) => {
        return http.onRequest(fn);
    };

    protected stored$ = <T extends string>(path: T, fn: (query?: TQuery) => Promise<any>) => {
        return fs.onDocumentCreated(path, (event) => fn(event.data));
    };

    protected changed$ = <T extends string>(path: T, fn: (before?: TQuery, after?: TQuery) => Promise<any>) => {
        return fs.onDocumentUpdated(path, (event) => {
            const { data } = event;
            return fn(data?.before, data?.after);
        });
    };

    protected removed$ = <T extends string>(path: T, fn: (query?: TQuery) => Promise<any>) => {
        return fs.onDocumentDeleted(path, (event) => fn(event.data));
    };

    protected cud$ = <T extends string>(path: T, fn: (before?: TDoc, after?: TDoc) => Promise<any>) => {
        return fs.onDocumentWritten(path, (event) => {
            const { data } = event;
            return fn(data?.before, data?.after);
        });
    };

    protected action$ = <T extends string>(path: T, fn: IProps) => {
        return fs.onDocumentWritten<T>(path, async (event) => {
            const { data } = event;
            const before = data?.before.data();
            const after = data?.after.data();

            // CREATED
            if (!before && after) {
                await fn.onCreated(after, Cud.create);
            }

            // UPDATED
            else if (before && after) {
                await fn.onChanged(before, after, Cud.update);
            }

            // DELETED
            else if (before && !after) {
                await fn.onCleared(before, Cud.delete);
            }
        });
    };
}

export default ICachedService;
