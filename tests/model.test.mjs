import test from "node:test";
import assert from "node:assert/strict";
import { select, reverse, bytes } from "../src/model.ts";
const r = { id: "power:1", before: "a", after: "b", undo: true, label: "plan" };
test("exclusive plans and protected items", () => {
  const selected = select([r], { ...r, id: "power:2" });
  assert.equal(selected.length, 1);
  assert.equal(selected[0].id, "power:2");
  assert.deepEqual(select([], { ...r, after: "" }), []);
});
test("inverse and size", () => {
  assert.deepEqual(reverse(reverse(r)), r);
  assert.equal(bytes(1024), "1.0 KiB");
  assert.equal(bytes(undefined), "—");
});
