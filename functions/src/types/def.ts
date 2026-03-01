import { Cud } from "./enum";
import { TData, TValue } from "./type";
import { FieldValue, Timestamp } from "firebase-admin/firestore";

interface IBase {
    id: string;
    name?: string;
    created_at: TValue;
    updated_at?: TValue;
    deleted_at?: TValue;
}

abstract class IModel<TState, TPayload = TData> {
    /// Protected property to hold the current state of the model
    private _data: TState;
    protected time$ = FieldValue.serverTimestamp();
    protected key$ = (data: TData) => {
        return { id: data.id ?? "" };
    };

    /// Constructor that initializes the model's state by transforming the input payload
    constructor(data: TPayload) {
        this._data = this.transform$(data);
    }

    /// Getter for the model's state, which returns the current data of the model
    public get state(): TState {
        return this._data;
    }

    // Setter for payload, which transforms the input data and updates the model's state
    public set payload(data: TPayload) {
        this._data = this.transform$(data);
    }

    /// Abstract method to transform input data into the model's state
    protected abstract transform$(data: TPayload): TState;
}

interface IProps {
    onCreated(data: TData, type?: Cud): Promise<void>;
    onChanged(before: TData, after: TData, type?: Cud): Promise<void>;
    onCleared(data: TData, type?: Cud): Promise<void>;
}

export { IBase, IModel, IProps, Timestamp };
