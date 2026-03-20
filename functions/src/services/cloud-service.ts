import { TBatch } from "../types/type";
import { Pool, QueryResultRow } from "pg";
import { initializeApp } from "firebase-admin/app";
import { setGlobalOptions } from "firebase-functions/v2";
import { getFirestore, Transaction } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { Connector, IpAddressTypes } from "@google-cloud/cloud-sql-connector";
import { Secret } from "../types/enum";

abstract class ICloudService {
    public static init() {
        const app = initializeApp();
        setGlobalOptions({ maxInstances: 10 });
        getFirestore(app).settings({ ignoreUndefinedProperties: true });
    }

    protected readonly db$ = getFirestore();
    protected readonly cache$ = getStorage();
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

    protected pool$ = async () => {
        const _cnx = new Connector();
        let _pool: Pool | null = null;

        try {
            const opts = await _cnx.getOptions({
                ipType: IpAddressTypes.PUBLIC,
                instanceConnectionName: Secret.iname,
            });

            _pool = new Pool({
                ...opts,
                user: Secret.udb,
                database: Secret.udb,
                password: Secret.pwd,
                max: 10, // max pool connections
                idleTimeoutMillis: 30000, // close idle connections after 30s
                connectionTimeoutMillis: 5000, // fail fast if can't connect
            });

            // Verify connectivity without consuming a connection permanently
            const client = await _pool.connect();
            client.release();
            console.log("Connected to Cloud SQL successfully!");

            return _pool;
        } catch (error) {
            // Cleanup pool if initialization fails
            if (_pool) await _pool.end().catch(() => {});
            console.error("Failed to initialize Cloud SQL pool:", error);
            throw error; // Re-throw so callers are aware of the failure
        }
    };

    protected query$ = async <T extends QueryResultRow>(command: string, values: any[]) => {
        const _pull = await this.pool$();
        return _pull.query<T>(command, values);
    };
}

export default ICloudService;
