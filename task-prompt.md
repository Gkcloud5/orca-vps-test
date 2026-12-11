# Standard agent task

Every agent in the Orca test gets exactly this prompt, word for word, in its own git worktree.

**Repo:** [fastify/fastify](https://github.com/fastify/fastify) at tag `v5.12.9` (commit `8c17506850d66cd2cd6180460921635be4ddf7e3`)
**Model:** Claude Haiku 5.5
**Time limit:** 15 minutes per agent

## Prompt

```text
In this repository, open test/internals/req-id-gen-factory.test.js and lib/req-id-gen-factory.js.

Add two new tests to the end of test/internals/req-id-gen-factory.test.js, in the same style as the existing tests:

1. When requestIdHeader is set and the request has that header with an empty string value, the generated id is used instead (the empty string is not returned).
2. getGenReqId(server, req) calls the generator stored on the server under the kGenReqId symbol and returns its result.

Do not change any file in lib/. Do not change the existing tests.

When done, run:
node --test test/internals/req-id-gen-factory.test.js

All tests must pass. Reply with the number of tests that passed.
```

## How we score each agent

| Check | Pass if |
|---|---|
| Finished in time | Done within 15 minutes |
| Tests pass | `node --test test/internals/req-id-gen-factory.test.js` shows 0 failures |
| Scope | `git diff --stat` shows only `test/internals/req-id-gen-factory.test.js` changed |
| Both cases covered | Reading the diff: one empty-header test, one `getGenReqId` test |
