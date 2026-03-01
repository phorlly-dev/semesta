import { IModel } from "../types/def";
import { ICount, IHashtag } from "../types/object";
import { TData } from "../types/type";

class Hashtag extends IModel<IHashtag> {
    protected transform$(data: TData): IHashtag {
        return {
            id: data.id ?? "",
            name: data.name ?? "",
            count: data.count ?? 1,
            score: data.score ?? 0,
            banned: data.banned ?? false,
            last_used_at: this.time$,
            created_at: data.created_at ?? this.time$,
        };
    }
}

class DailyCount extends IModel<ICount> {
    protected transform$(data: TData): ICount {
        return {
            id: data.id ?? "",
            count: data.count ?? 1,
            created_at: data.created_at ?? this.time$,
        };
    }
}

export { Hashtag, DailyCount };
