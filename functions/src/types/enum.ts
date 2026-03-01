enum Kind {
    post = "post",
    like = "like",
    save = "save",
    media = "media",
    view = "view",
    share = "share",
    quote = "quote",
    reply = "reply",
    repost = "repost",
    following = "following",
    follower = "follower",
}

enum Table {
    post = "posts",
    like = "likes",
    save = "saves",
    view = "views",
    share = "shares",
    quote = "quotes",
    reply = "replies",
    repost = "reposts",
    user = "users",
    tag = "hashtags",
    mention = "mentions",
    count = "daily_counts",
    following = "following",
    follower = "followers",
}

enum Cud {
    create,
    update,
    delete,
}

enum Index {
    human = "make_friendship",
    content = "prod_content",
}

enum Path {
    post = `${Table.post}/{id}`,
    user = `${Table.user}/{id}`,
    reply = `${Table.post}/{pid}/${Table.reply}/{id}`,
    follow = `${Table.user}/{id}/${Table.following}/{uid}`,
    like = `${Table.post}/{id}/${Table.like}/{uid}`,
    repost = `${Table.post}/{id}/${Table.repost}/{uid}`,
    save = `${Table.post}/{id}/${Table.save}/{uid}`,

    sublike = `${Table.post}/{pid}/${Table.reply}/{id}/${Table.like}/{uid}`,
    subrepost = `${Table.post}/{pid}/${Table.reply}/{id}/${Table.repost}/{uid}`,
    subsave = `${Table.post}/{pid}/${Table.reply}/{id}/${Table.save}/{uid}`,
}

export { Table, Path, Kind, Cud, Index };
