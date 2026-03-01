import { DocumentData, FieldValue, Firestore, WriteBatch } from "firebase-admin/firestore";
import { DocumentSnapshot, QueryDocumentSnapshot } from "firebase-functions/v2/firestore";

type TData = DocumentData;
type TStore = Firestore;
type TBatch = WriteBatch;
type TDoc = DocumentSnapshot;
type TQuery = QueryDocumentSnapshot;
type TParams = Record<string, string>;
type TValue = FieldValue;

export { TData, TDoc, TQuery, TStore, TBatch, TParams, TValue };
