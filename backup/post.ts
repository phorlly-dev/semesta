//=====================================Toggle==================================
//  private _toggle = (data: TData) => {
//         const { id, pid, uid, name, type } = data;
//         const _ref = this.col$(Table.post);

//         return this.execute$(async (run) => {
//             // Determine the reference path based on whether this is a reply or post
//             const postRef = pid ? _ref.doc(pid).collection(Table.reply).doc(id) : _ref.doc(id);
//             const reactionRef = postRef.collection(name).doc(uid);

//             // Verify post exists
//             if (!(await run.get(postRef)).exists) throw new HttpsError("not-found", "No post found for the given ID");

//             // Check if reaction already exists
//             if ((await run.get(reactionRef)).exists) {
//                 // Remove reaction & decrement stats
//                 run.delete(reactionRef);
//                 run.update(postRef, { [`stats.${name}`]: this.sub$ });

//                 return { liking: false };
//             } else {
//                 // Add reaction & increment stats
//                 const reaction = new Reaction({ id, tid: uid, type }).state;
//                 run.set(reactionRef, reaction);
//                 run.update(postRef, { [`stats.${name}`]: this.add$ });

//                 return { liking: true };
//             }
//         });
//     };

// public get setToggle() {
//     return this.ask$(async (auth, data) => {
//         const uid = auth?.uid;
//         const params: TData = data?.props ?? {};

//         if (!uid) throw new HttpsError("unauthenticated", "Login required");
//         if (!params) throw new HttpsError("invalid-argument", "Invalid data provided for toggling reaction.");

//         return this._toggle({ ...params, uid });
//     });
// }
