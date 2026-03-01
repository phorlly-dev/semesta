import FeedRepository from "../repositories/feed-repository";

class FeedController {
    private _repo: FeedRepository;

    constructor() {
        this._repo = new FeedRepository();
    }

    public onPost() {
        return this._repo.setPost;
    }

    public onReply() {
        return this._repo.setReply;
    }

    public onLike() {
        return this._repo.setLikeInPost;
    }

    public onSublike() {
        return this._repo.setLikeInReply;
    }

    public onRepost() {
        return this._repo.setRepostInPost;
    }

    public onSubrepost() {
        return this._repo.setRepostInReply;
    }

    public onSave() {
        return this._repo.setSaveInPost;
    }

    public onSubsave() {
        return this._repo.setSaveInReply;
    }
}

export default FeedController;
