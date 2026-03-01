import Configure from "./services/firebase-service";
import WriterController from "./controllers/writer-controller";
import FeedController from "./controllers/feed-controller";

/// Initialize services
Configure.init();
const author = new WriterController();
const feed = new FeedController();

///Define variables to export
const onUser = author.onUser();
const onFollow = author.onFollow();

const onPost = feed.onPost();
const onReply = feed.onReply();

const onLike = feed.onLike();
const onSublike = feed.onSublike();

const onRepost = feed.onRepost();
const onSubrepost = feed.onSubrepost();

const onSave = feed.onSave();
const onSubsave = feed.onSubsave();

// Export mothods to be used as cloud functions
export { onFollow, onUser, onPost, onReply, onSave, onSubsave, onLike, onSublike, onRepost, onSubrepost };
