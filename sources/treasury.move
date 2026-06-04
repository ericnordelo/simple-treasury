/// Workshop demo: a minimal treasury whose `spend` is gated purely by the
/// `&Auth<TreasurerRole>` parameter. There is no role check in the body — the
/// parameter type is the authorization.
module treasury_demo::treasury;

use openzeppelin_access::access_control::Auth;
use sui::event;
use treasury_demo::roles::TreasurerRole;

/// Requested spend exceeds the available balance.
#[error(code = 0)]
const EInsufficientBalance: vector<u8> = "Treasury balance is too low for this spend";

/// Shared treasury. Holds a plain balance counter for demo clarity — the point
/// of the demo is the authorization model, not coin mechanics.
public struct Treasury has key, store {
    id: UID,
    balance: u64,
}

/// Emitted on every successful spend.
public struct Spent has copy, drop {
    amount: u64,
    recipient: address,
    remaining: u64,
}

fun init(ctx: &mut TxContext) {
    let treasury = Treasury { id: object::new(ctx), balance: 10_000 };
    transfer::public_share_object(treasury);
}

/// Spend `amount` from the treasury to `recipient`.
///
/// Authorization is the `&Auth<TreasurerRole>` parameter: the caller must have
/// minted it from the registry earlier in this PTB, which requires holding
/// `TreasurerRole`. The body performs no role check of its own.
public fun spend(
    treasury: &mut Treasury,
    _: &Auth<TreasurerRole>,
    amount: u64,
    recipient: address,
) {
    assert!(treasury.balance >= amount, EInsufficientBalance);
    treasury.balance = treasury.balance - amount;
    event::emit(Spent { amount, recipient, remaining: treasury.balance });
}

/// Current treasury balance.
public fun balance(treasury: &Treasury): u64 {
    treasury.balance
}
