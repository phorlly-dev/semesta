import { Kind } from "./enum";
import { IBase } from "./def";
import { TValue } from "./type";

interface IHashtag extends IBase {
    count: number;
    score: number;
    banned: boolean;
    last_used_at: TValue;
}

interface ICount extends IBase {
    count: number;
}

interface IReaction extends IBase {
    type: Kind;
    tid: string;
    removed: boolean;
}

interface IMention extends IBase {
    url: string;
    uname: string;
    verified: boolean;
}

interface IStats {
    like: number;
    view: number;
    reply: number;
    repost: number;
    quote: number;
    save: number;
    share: number;
}

interface IFollow {
    i: number;
    u: number;
}

interface IMedia {
    url: string;
    path: string;
    type: string;
    others: string[];
}

interface IUser extends IBase {
    gender: string;
    email: string;
    uname: string;
    bio: string;
    website: string;
    location: string;
    objectID: string;
    media: IMedia;
    follows: IFollow;
    birthdate: TValue;
    edited: boolean;
    removed: boolean;
    verified: boolean;
}

interface IFeed extends IBase {
    uid: string;
    title: string;
    location: string;
    media: IMedia[];
    stats: IStats;
    type: string;
    pid: string;
    objectID: string;
    visible: string;
    edited: boolean;
    removed: boolean;
    hashtags: string[];
    mentions: string[];
}

interface IQUser {
    uid: string;
    username: string;
    name: string;
    verified: boolean;
    avatar: string;
}

export { IHashtag, ICount, IReaction, IMedia, IStats, IMention, IFollow, IUser, IFeed, IQUser };
