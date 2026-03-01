import { TBatch } from "../types/type";
import { initializeApp } from "firebase-admin/app";
import { setGlobalOptions } from "firebase-functions";
import { getFirestore, Transaction } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";

abstract class IFirebaseService {
    public static init() {
        initializeApp();
        setGlobalOptions({ maxInstances: 10 });
        getFirestore().settings({ ignoreUndefinedProperties: true });
    }

    protected db$ = getFirestore();
    protected cache$ = getStorage();
    protected clearCache$ = (path: string) => {
        return this.cache$.bucket().file(path).delete();
    };

    protected col$ = (name: string) => {
        return this.db$.collection(name);
    };

    protected doc$ = (path: string) => {
        return this.db$.doc(path);
    };

    protected subcol$ = (name: string) => {
        return this.db$.collectionGroup(name);
    };

    protected submit$ = (fn: (run: TBatch) => Promise<void>) => {
        return fn(this.db$.batch());
    };

    protected execute$ = <T>(fn: (run: Transaction) => Promise<T>) => {
        return this.db$.runTransaction<T>(fn);
    };
}

export default IFirebaseService;
