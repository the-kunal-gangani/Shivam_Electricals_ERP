import { Counter } from '../models/counter.js';

export async function nextSeq(session, key) {
    const doc = await Counter.findOneAndUpdate(
        { _id: key },
        { $inc: { seq: 1 } },
        { upsert: true, returnDocument: 'after', session }
    ).lean();
    return doc.seq;
}