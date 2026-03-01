///============================Follow=======================
//  public get setFollow() {
//         return this.ask$((auth, data) => {
//             const id = auth?.uid;
//             const tid: string = data?.target_id;

//             if (!id) throw new HttpsError("unauthenticated", "Login required");
//             if (!tid || id === tid) throw new HttpsError("invalid-argument", "Invalid target user.");

//             return this._follow(id, tid);
//         });
//     }

// private _follow = (id: string, tid: string) => {
//     const iref = this.col$(Table.user).doc(id);
//     const uref = this.col$(Table.user).doc(tid);

//     const { follower, following } = Table;
//     const following_ref = iref.collection(following).doc(tid);
//     const follower_ref = uref.collection(follower).doc(id);

//     return this.execute$(async (run) => {
//         const toggle = (existing = true) => {
//             run.update(iref, { [following]: existing ? this.sub$ : this.add$ });
//             run.update(uref, { [follower]: existing ? this.sub$ : this.add$ });
//         };

//         if ((await run.get(following_ref)).exists) {
//             // UNFOLLOW
//             run.delete(following_ref);
//             run.delete(follower_ref);

//             toggle();
//             return { following: false };
//         } else {
//             // FOLLOW
//             const data = { id, tid };
//             run.set(following_ref, new Reaction({ ...data, type: Kind.following }).state);
//             run.set(follower_ref, new Reaction({ ...data, type: Kind.follower }).state);

//             toggle(false);
//             return { following: true };
//         }
//     });
// };
//   private _resolver = async (data: TData, inactive = false) => {
//         if (!data) return;

//         const state = new Reaction(data).state;
//         const _ref = this.col$(Table.user);
//         const iref = _ref.doc(state.id);
//         const uref = _ref.doc(state.tid);

//         await this.execute$(async (run) => {
//             // 1. Read both documents
//             const idoc = await run.get(iref);
//             const udoc = await run.get(uref);

//             if (!idoc.exists || !udoc.exists) throw "Document does not exist!";

//             // 2. Get current arrays (default to [0, 0] if missing)
//             const iFollows: number[] = [...(idoc.data()?.follows ?? [0, 0])];
//             const uFollows: number[] = [...(udoc.data()?.follows ?? [0, 0])];

//             const change = inactive ? ((iFollows[0] || uFollows[1]) <= 0 ? 0 : -1) : 1;

//             // 3. Modify by index in memory
//             iFollows[0] += change;
//             uFollows[1] += change;

//             // 4. Write back the entire updated arrays
//             run.update(iref, { follows: iFollows });
//             run.update(uref, { follows: uFollows });
//         });
//     };
