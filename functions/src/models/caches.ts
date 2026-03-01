import { IModel } from "../types/def";
import { IFeed, IMedia, IUser } from "../types/object";
import { TData } from "../types/type";

class Media extends IModel<IMedia> {
    protected transform$(data: TData): IMedia {
        return {
            url: data.url ?? "",
            path: data.path ?? "",
            type: data.type ?? "image",
            others: data.others ?? [],
        };
    }
}

class User extends IModel<IUser> {
    protected transform$(data: TData): IUser {
        return {
            ...this.key$(data),
            gender: data.gender ?? "other",
            email: data.email ?? "",
            uname: data.uname ?? "",
            name: data.name ?? "",
            bio: data.bio ?? "",
            objectID: data.id ?? "",
            website: data.website ?? "",
            location: data.location ?? "",
            media: data.media ?? {},
            follows: data.follows ?? {},
            birthdate: data.birthdate,
            edited: data.edited ?? false,
            removed: data.removed ?? false,
            verified: data.verified ?? false,
            created_at: data.created_at ?? this.time$,
            updated_at: this.time$,
        };
    }
}

class Feed extends IModel<IFeed> {
    protected transform$(data: TData): IFeed {
        return {
            ...this.key$(data),
            objectID: data.id ?? "",
            uid: data.uid ?? "",
            title: data.title ?? "",
            location: data.location ?? "",
            media: data.media ?? [],
            stats: data.stats ?? {},
            type: data.type ?? "",
            pid: data.pid ?? "",
            visible: data.visible ?? "",
            edited: data.edited ?? false,
            removed: data.removed ?? false,
            hashtags: data.hashtags ?? [],
            mentions: data.mentions ?? [],
            created_at: data.created_at ?? this.time$,
            updated_at: this.time$,
        };
    }
}

export { Media, User, Feed };
