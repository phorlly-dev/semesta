import { Hashtag, DailyCount } from "../models/stats";
import ICachedService from "../services/cached-service";
import { Index, Kind, Path, Table } from "../types/enum";
import { TData } from "../types/type";
import { IMedia } from "../types/object";
import { IProps } from "../types/def";
import { Feed } from "../models/caches";

class FeedRepository extends ICachedService {
    ///Main Funtions
    public get setPost() {
        return this.action$(Path.post, this._handler);
    }

    public get setReply() {
        return this.action$(Path.reply, this._handler);
    }

    ///Sub Functions
    public get setLikeInPost() {
        return this.action$(Path.like, this._resolver(Kind.like));
    }

    public get setLikeInReply() {
        return this.action$(Path.sublike, this._resolver(Kind.like));
    }

    public get setRepostInPost() {
        return this.action$(Path.repost, this._resolver(Kind.repost));
    }

    public get setRepostInReply() {
        return this.action$(Path.subrepost, this._resolver(Kind.repost));
    }

    public get setSaveInPost() {
        return this.action$(Path.save, this._resolver(Kind.save));
    }

    public get setSaveInReply() {
        return this.action$(Path.subsave, this._resolver(Kind.save));
    }

    ///Helper Functions
    private _resolver = (name: string): IProps => {
        return {
            onCreated: async (data, kind) => {
                await this._toggle({ ...data, kind }, name);
            },
            onChanged: async (_before, _after) => {},
            onCleared: async (data, kind) => {
                await this._toggle({ ...data, kind }, name);
            },
        };
    };

    private _handler: IProps = {
        onCreated: async (data, kind) => {
            await Promise.allSettled([
                this._hashtags(data?.hashtags ?? []),
                this._stats({ ...data, kind }),
                this._search({ ...data, kind }),
            ]);
        },
        onChanged: async (before, after, kind) => {
            await this._search({ ...after, oid: before.id, kind });
        },
        onCleared: async (data, kind) => {
            await Promise.allSettled([
                this._media(data?.media ?? []),
                this._stats({ ...data, kind }),
                this._search({ ...data, kind }),
            ]);
        },
    };

    private _stats = async (data?: TData) => {
        if (!data?.pid) return;

        const { pid, type } = new Feed(data).state;
        const validTypes = ["quote", "reply"];

        if (!validTypes.includes(type)) return;

        const ref = this.col$(Table.post).doc(pid);
        const start = this.check$(data.kind);
        const operation = start.d ? this.sub$ : this.add$;

        await ref.update({
            [`stats.${type}`]: operation,
        });
    };

    private _hashtags = async (hashtags?: string[]) => {
        if (!hashtags?.length) return;

        for (const name of new Set(hashtags)) {
            /// Prepare references for hashtag and daily count documents
            const id = name.toLowerCase();
            const ref = this.col$(Table.tag).doc(id);
            const col = ref.collection(Table.count);
            const sref = col.doc(this.today$);

            // Fetch both documents in parallel
            const [res, sres, query] = await Promise.all([
                ref.get(),
                sref.get(),
                col.orderBy(this.did$, "desc").where(this.did$, ">=", this.ago$()).get(),
            ]);

            /// Extract data from documents
            const tag = res.exists ? res.data() : null;
            const daily = sres.exists ? sres.data() : null;

            // Calculate recent total and score
            let total = 0;
            query.forEach((doc) => {
                total += doc.data()?.count ?? 0;
            });

            /// Calculate new score and update both documents
            const score: number = total * 3 + (tag?.count ?? 0) * 0.2;
            await Promise.all([
                ref.set(new Hashtag({ ...tag, id, name, score, count: this.add$ }).state, { merge: true }),
                sref.set(new DailyCount({ ...daily, id: this.today$, count: this.add$ }).state, { merge: true }),
            ]);
        }
    };

    private _media = async (media?: IMedia[]) => {
        if (!media?.length) return;

        media.forEach(async (value) => {
            await Promise.all([this.clearElse$(value?.path), this.clearElse$(value?.others[1])]);
        });
    };

    private _toggle = async (data: TData, name: string) => {
        if (!data) return;

        const { id, pid } = new Feed(data).state;
        const _ref = this.col$(Table.post);
        const ref = pid ? _ref.doc(pid).collection(Table.reply).doc(id) : _ref.doc(id);

        const start = this.check$(data.kind);
        await ref.update({ [`stats.${name}`]: start.d ? this.sub$ : this.add$ });
    };

    private _search = async (data: TData) => {
        if (!data) return;

        const indexName = Index.content;
        const state = new Feed(data).state;
        const setObject = this.find$.saveObject({ indexName, body: state });
        const clearObject = (objectID: string) => this.find$.deleteObject({ indexName, objectID });

        const start = this.check$(data.kind);
        if (start.u) await Promise.all([clearObject(data.oid), setObject]);
        else if (start.d) await clearObject(state.objectID);
        else await setObject;
    };
}

export default FeedRepository;
