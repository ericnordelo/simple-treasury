# Demo PTBs

After publishing, populate these values from the publish output and paste them
into the console.

```bash
export ADMIN_ADDRESS=0x1c1795076b0d3a3613b8a55d4fb7a9db952517c9f6539c9e006ad0ecba30e34f
export GRANTEE_ADDRESS=0xadf6b04ccce6d533e3de45d760f57614ca450a3c2bdf542130fb0c25e493905a

export OZ_ACCESS_PACKAGE=0xb357701a05fd1e26b42b167dcadc1c3cf5e521448ceb8fdb088402f7390465d7
export TREASURY_DEMO_PACKAGE=0x2ab14e2d359c1a10505be22b1da1a5bf3bb5d67a96d25e7d003d66a28edd3dc4
export ACCESS_CONTROL_OBJECT=0xb9a89ae46ba3e21884bab8fb4cebe908ed0da2ddfa237b69a302dae0f67bba6e
export TREASURY_OBJECT=0xee8da6e133a7367a3bd132dd749ee065bc8e326259c0f67ce9576296cb214d21

export SPEND_AMOUNT=100
export SPEND_RECIPIENT=0x1c1795076b0d3a3613b8a55d4fb7a9db952517c9f6539c9e006ad0ecba30e34f
```


## Grant TreasurerRole

Run this as the publisher/admin address that holds `AdminRole`.

```bash
sui client switch --address "$ADMIN_ADDRESS"

sui client ptb \
  --move-call "$OZ_ACCESS_PACKAGE::access_control::grant_role<$TREASURY_DEMO_PACKAGE::roles::ROLES,$TREASURY_DEMO_PACKAGE::roles::TreasurerRole>" \
    "@$ACCESS_CONTROL_OBJECT" \
    "@$GRANTEE_ADDRESS"
```

## Spend As Treasurer

Run this as the grantee address that now holds `TreasurerRole`.

```bash
sui client switch --address "$GRANTEE_ADDRESS"

sui client ptb \
  --move-call "$OZ_ACCESS_PACKAGE::access_control::new_auth<$TREASURY_DEMO_PACKAGE::roles::ROLES,$TREASURY_DEMO_PACKAGE::roles::TreasurerRole>" \
    "@$ACCESS_CONTROL_OBJECT" \
  --assign auth \
  --move-call "$TREASURY_DEMO_PACKAGE::treasury::spend" \
    "@$TREASURY_OBJECT" \
    auth \
    "$SPEND_AMOUNT" \
    "@$SPEND_RECIPIENT"
```
