import ICachedService from "../services/cached-service";
import * as exp from "express";
import { TData } from "../types/type";
import { User } from "../models/caches";
import { Command, Path } from "../types/enum";
import { IQUser } from "../types/object";

class SearchRepository extends ICachedService {
    public get getUsers() {
        return this._search;
    }

    public get setUser() {
        return this.action$(Path.user, {
            onCreated: async (data, _type) => {
                await this._sync(data);
            },
            onChanged: async (_before, after, _type) => {
                await this._sync(after);
            },
            onCleared: async (_data, _type) => {},
        });
    }

    private _search = async (req: exp.Request, res: exp.Response) => {
        const result = await this.query$<IQUser>(Command.get_user, [`${req.query.input}%`]);

        res.json(result.rows);
    };

    private _sync = async (data: TData) => {
        if (!data) return;

        const state = new User(data).state;
        await this.query$<IQUser>(Command.set_user, [
            state.id,
            state.uname,
            state.name,
            state.verified,
            state.media.url,
        ]);
    };
}

export default SearchRepository;
