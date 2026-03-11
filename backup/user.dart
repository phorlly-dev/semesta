//====================================Toggle Follow================================================
// AsWait toggleMember(String i, String u) async {
//   if (i == u) return;

//   final meRef = collection(colName).doc(i);
//   final themRef = collection(colName).doc(u);

//   // 🔐 Source of truth
//   final followingRef = meRef.collection(following).doc(u);
//   final followerRef = themRef.collection(followers).doc(i);

//   await execute((run) async {
//     // Check the EDGE, not the user
//     final edgeSnap = await run.get(followingRef);

//     // Read counts once (prevents negative drift)
//     final meSnap = await run.get(meRef);
//     final themSnap = await run.get(themRef);

//     final meFollowing = (meSnap.data()?[following] ?? 0) as int;
//     final themFollowers = (themSnap.data()?[followers] ?? 0) as int;

//     if (edgeSnap.exists) {
//       // -------- UNFOLLOW --------
//       run.delete(followingRef);
//       run.delete(followerRef);
//       run.update(meRef, {following: meFollowing > 0 ? meFollowing - 1 : 0});
//       run.update(themRef, {
//         followers: themFollowers > 0 ? themFollowers - 1 : 0,
//       });
//       invalidateFollowCache(i);
//       invalidateFollowCache(u);
//     } else {
//       // -------- FOLLOW --------
//       final data = Reaction(id: i, did: u, kind: FeedKind.following);

//       run.set(followingRef, data.toPayload());
//       run.set(
//         followerRef,
//         data.copyWith(kind: FeedKind.followers).toPayload(),
//       );
//       run.update(meRef, {following: meFollowing + 1});
//       run.update(themRef, {followers: themFollowers + 1});
//     }
//   });
// }

//===============================Create Account========================================
// AsWait createUser(Author model) async {
//   final ki = model.id;
//   final ku = model.uname;

//   final uref = collection(users).doc(model.id);
//   final mref = collection(mentions).doc(ku.toLowerCase());

//   final payload = Mention(
//     id: ki,
//     url: url,
//     uname: ku,
//     name: model.name,
//   ).toPayload();

//   await uref.set(model.toPayload());

//   await submit((run) async {
//     run.set(uref, model.toPayload());
//     // run.set(mref, payload);
//     await run.commit();
//   });
// }

//================================Update Profile=======================
  // AsWait updateUser(Author model, [File? avatarFile, File? coverFile]) async {
  //   final ki = model.id;
  //   final ku = model.uname;
  //   final media = model.media;

  //   final uref = collection(users).doc(ki);
  //   // final mref = collection(mentions).doc(ku.toLowerCase());

  //   // Upload new files if provided
  //   final avatarMedia = await pushFile(ki, avatarFile, StoredIn.avatar);
  //   final coverMedia = await pushFile(ki, coverFile, StoredIn.cover);

  //   // Update user model with new file URLs
  //   final cached = Media(
  //     url: avatarMedia?.url ?? media.url,
  //     path: avatarMedia?.path ?? media.path,
  //     others: coverMedia != null ? [coverMedia.url, coverMedia.path] : const [],
  //   );
  //   final updatedUser = model.copyWith(edited: true, media: cached);

  //   // Delete old files only if new ones were uploaded
  //   if (avatarFile != null && media.path.isNotEmpty) {
  //     await deleteFile(media.path);
  //   }

  //   final coverPath = media.others;
  //   if (coverFile != null && coverPath.isNotEmpty) {
  //     await deleteFile(coverPath[1]);
  //   }

  //   // Create updated asset with new or existing colNames
  //   final updatedMention = Mention(
  //     id: ki,
  //     uname: ku,
  //     name: model.name,
  //     verified: model.verified,
  //     createdAt: model.createdAt,
  //     url: avatarMedia?.url ?? media.url,
  //   ).copyWith();

  //   // Batch update both documents
  //   await submit((run) async {
  //     run.update(uref, updatedUser.toPayload());
  //     run.update(mref, updatedMention.toPayload());
  //     await run.commit();
  //     clearCached(ki);
  //   });
  // }
//==============================User Follow===========
  // Waits<Reaction> getFollows(
  //   String uid, {
  //   int limit = 30,
  //   bool i = true,
  // }) async {
  //   final key = _key(uid, limit, i);
  //   if (_followCache.containsKey(key)) return _followCache[key]!;

  //   final data = i
  //       ? await getReactions({keyId: uid}, limit: limit, col: following)
  //       : await getReactions({targetId: uid}, limit: limit);

  //   _followCache[key] = data;
  //   return data;
  // }

  //   Waits<AuthedView> loadUserFollowing(
  //   String uid, [
  //   QueryMode mode = QueryMode.normal,
  // ]) async {
  //   final actions = await urepo.getFollows(uid);
  //   if (actions.isEmpty) return const [];

  //   final keys = actions.toKeys((value) => value.tid);
  //   final users = await urepo.getInOrder(keys, mode: mode);
  //   return users.fromFollow(actions, (value) => value.tid);
  // }

  //========================View Status=============
//   class StatusView with ChangeNotifier {
//   final Author author;
//   final bool authed;
//   bool iFollow;
//   final bool uFollow;
//   Follow get follows => author.follows;

//   StatusView(
//     this.author, {
//     this.authed = false,
//     this.iFollow = false,
//     this.uFollow = false,
//   });

//   StatusView copyWith({
//     Author? author,
//     Author? actor,
//     bool? authed,
//     bool? iFollow,
//     bool? uFollow,
//   }) => StatusView(
//     author ?? this.author,
//     authed: authed ?? this.authed,
//     iFollow: iFollow ?? this.iFollow,
//     uFollow: uFollow ?? this.uFollow,
//   );

//   void toggle() {
//     int v = follows.i;
//     iFollow = !iFollow;
//     author.copyWith(follows: follows.copyWith(i: iFollow ? v++ : v--));
//     notifyListeners();
//   }
// }

//=====================Follow State=================
// class FollowTile extends StatelessWidget {
//   final Author _user;
//   const FollowTile(this._user, {super.key});

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder(
//       stream: actrl.status$(_user.id),
//       builder: (_, snapshot) {
//         if (!snapshot.hasData) return const AnimatedCard();

//         final state = snapshot.data!;
//         return Animated(
//           child: DirectionY(
//             children: [
//               if (state.uFollow) FollowBanner(start: 36),

//               SamepleHeader(
//                 spacing: 24,
//                 padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 6, 8),
//                 leading: AnimatedAvatar(
//                   MediaSource.network(_user.media.url),
//                   padding: const EdgeInsetsDirectional.only(top: 6),
//                 ),
//                 actions: [
//                   if (!state.authed)
//                     AnimatedBuilder(
//                       animation: state,
//                       builder: (_, child) {
//                         return FollowButton(
//                           state.chekedFollow,
//                           onPressed: () {
//                             if (state.iFollow) {
//                               context.dialog(
//                                 title: CombinedText(
//                                   primary: 'Unfollow',
//                                   secondary: '${_user.uname}?',
//                                 ),
//                                 children: [Text(unfollow)],
//                                 onConfirm: () {
//                                   state.toggle();
//                                   context.pop();
//                                   actrl.toggleFollow(state);
//                                 },
//                                 labelBtn: 'Unfollow',
//                                 iconBtn: Icons.person_remove_sharp,
//                                 color: context.onSurface,
//                               );
//                             } else {
//                               state.toggle();
//                               actrl.toggleFollow(state);
//                             }
//                           },
//                         );
//                       },
//                     ),
//                 ],
//                 children: [
//                   DisplayName(_user.name, maxChars: 32),
//                   Username(_user.uname, maxChars: 50),
//                   if (_user.bio.isNotEmpty) ...[
//                     SizedBox(height: 6),
//                     Bio(_user.bio),
//                   ],
//                 ],
//               ),

//               const BreakSection(bold: .4),
//               const SizedBox(height: 8),
//             ],
//           ),
//           onTap: () async {
//             await context.openProfile(_user.id, state.authed);
//           },
//         );
//       },
//     );
//   }
// }
