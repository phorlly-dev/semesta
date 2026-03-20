import 'package:semesta/app/controllers/controller.dart';
import 'package:semesta/app/models/feed.dart';
import 'package:semesta/public/extensions/model_extension.dart';
import 'package:semesta/public/functions/custom_toast.dart';
import 'package:semesta/public/functions/func_helper.dart';
import 'package:semesta/public/helpers/audit_view.dart';
import 'package:semesta/public/helpers/feed_view.dart';
import 'package:semesta/public/helpers/generic_helper.dart';
import 'package:semesta/public/mixins/controller_mixin.dart';
import 'package:semesta/public/mixins/post_mixin.dart';
import 'package:semesta/public/utils/type_def.dart';

class ActionController extends IController<WriterView>
    with ActionControllerMixin {
  AsWait toggleFollow(String uid) => uctrl.toggleFollow(uid);

  AsWait toggleFavorite(Feed feed, [bool active = false]) async {
    await prepo.toggleReaction(currentUid, feed.toTarget);

    if (active) {
      final rid = feed.toId(puid: currentUid, kind: FeedKind.like);
      await sleep(callback: () => pctrl.clearFor(kl, rid));
    }
  }

  AsWait toggleBookmark(Feed feed, [bool active = false]) async {
    await prepo.toggleReaction(currentUid, feed.toTarget, ActionType.save);

    if (active) {
      final rid = feed.toId(puid: currentUid, kind: FeedKind.save);
      await sleep(callback: () => pctrl.clearFor(kb, rid));
      CustomToast.warning('Removed from Saved', title: 'Saved');
    } else {
      CustomToast.info('Added to Saved', title: 'Saved');
    }
  }

  AsWait toggleRepost(Feed feed, [bool active = false]) async {
    await prepo.toggleReaction(currentUid, feed.toTarget, ActionType.repost);
    pctrl.metaFor(kc).dirty = true;

    if (active) {
      final rid = feed.toId(puid: currentUid, kind: FeedKind.repost);
      pctrl.clearFor(kh, rid);
      pctrl.clearFor(kp, rid);
      pctrl.clearFor(kc, rid);
      CustomToast.warning('Removed from Posts', title: 'Reposts');
    } else {
      pctrl.addRepostToTabs(kp, feed);
      pctrl.addRepostToTabs(kc, feed);
      CustomToast.info('Added to Posts', title: 'Reposts');
    }
  }
}
