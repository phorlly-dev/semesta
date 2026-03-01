import ICachedService from "../services/cached-service";
import { Table, Path, Index } from "../types/enum";
import { TData } from "../types/type";
import { Mention, Reaction } from "../models/actions";
import { Media, User } from "../models/caches";

class WriterRepository extends ICachedService {
    ///Main Functions
    public get setUser() {
        return this.action$(Path.user, {
            onCreated: async (data, kind) => {
                await Promise.allSettled([this._mention({ ...data, kind }), this._search({ ...data, kind })]);
            },
            onChanged: async (before, after, kind) => {
                await Promise.allSettled([
                    this._mention({ ...after, kind }),
                    this._avatar(before, after),
                    this._search({ ...after, kind }),
                ]);
            },
            onCleared: async (data, kind) => {
                await Promise.allSettled([
                    this._avatar(data),
                    this._mention({ ...data, kind }),
                    this._search({ ...data, kind }),
                ]);
            },
        });
    }

    ///Sub Funtions
    public get setFollow() {
        return this.action$(Path.follow, {
            onCreated: async (data, kind) => {
                await this._resolver({ ...data, kind });
            },
            onChanged: async (_before, _after) => {},
            onCleared: async (data, kind) => {
                await this._resolver({ ...data, kind });
            },
        });
    }

    ///Helper Funtions
    private _resolver = async (data: TData) => {
        if (!data) return;

        const state = new Reaction(data).state;
        const _ref = this.col$(Table.user);
        const iref = _ref.doc(state.id);
        const uref = _ref.doc(state.tid);

        const start = this.check$(data.kind);
        const operation = start.d ? this.sub$ : this.add$;

        await Promise.all([iref.update({ "follows.i": operation }), uref.update({ "follows.u": operation })]);
    };

    private _avatar = async (before: TData, after?: TData) => {
        if (!before) return;

        const old_media = new Media(before?.media ?? {}).state;
        const new_media = new Media(after?.media ?? {}).state;

        before && after
            ? await Promise.all([
                  this.clearIf$(old_media?.path, new_media?.path),
                  this.clearIf$(old_media?.others[1], new_media?.others[1]),
              ])
            : await Promise.all([this.clearElse$(old_media?.path), this.clearElse$(old_media?.others[1])]);
    };

    private _mention = async (data: TData) => {
        if (!data) return;

        const state = new Mention({ ...data, url: data.media?.url }).state;
        const ref = this.col$(Table.mention).doc(state.uname.toLocaleLowerCase());

        const start = this.check$(data.kind);
        start.d ? await ref.delete() : await ref.set(state, { merge: true });
    };

    private _search = async (data: TData) => {
        if (!data) return;

        const indexName = Index.human;
        const state = new User(data).state;
        const setObject = this.find$.saveObject({ indexName, body: state });
        const clearObject = (objectID: string) => this.find$.deleteObject({ indexName, objectID });

        const start = this.check$(data.kind);
        if (start.u) await Promise.all([clearObject(state.id), setObject]);
        else if (start.d) await clearObject(state.objectID);
        else await setObject;
    };
}

export default WriterRepository;
