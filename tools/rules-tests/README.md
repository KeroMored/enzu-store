# Rules tests

Emulator tests for `firestore.rules` and `storage.rules`. They assert what a
guest, a self-registered account, a customer and an admin can and cannot do.

```bash
cd tools/rules-tests
npm install
npm test            # firestore.rules — 37 cases
npm run test:storage  # storage.rules — 11 cases
npm run test:attacks  # the same probes against the rules as they were before
                      # this change; they succeed, which is the finding
```

`attack-proof.js` is written to pass against the *old* rules: it demonstrates
the escalation and the cost-price leak. Run it against the current rules and the
attacks fail, which is the point.
