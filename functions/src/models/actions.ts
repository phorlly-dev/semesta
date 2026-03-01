import { IModel } from "../types/def";
import { Kind } from "../types/enum";
import { TData } from "../types/type";
import { IMention, IReaction } from "../types/object";

class Reaction extends IModel<IReaction, TData> {
    protected transform$(data: TData): IReaction {
        return {
            ...this.key$(data),
            tid: data.tid ?? "",
            type: data.type ?? Kind.like,
            removed: data.removed ?? false,
            created_at: this.time$,
        };
    }
}

class Mention extends IModel<IMention, TData> {
    protected transform$(data: TData): IMention {
        return {
            ...this.key$(data),
            url: data.url ?? "",
            name: data.name ?? "",
            uname: data.uname ?? "",
            updated_at: this.time$,
            verified: data.verified ?? false,
            created_at: data.created_at ?? this.time$,
        };
    }
}

export { Reaction, Mention };
