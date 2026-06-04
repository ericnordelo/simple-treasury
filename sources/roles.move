/// Workshop demo: the role namespace for the treasury example.
///
/// The module's One-Time Witness (`ROLES`) doubles as the root role. Every
/// managed role is defined here, in the same module as the root role, so they
/// all pass the library's home-module check.
module treasury_demo::roles;

use openzeppelin_access::access_control;

/// One-Time Witness for this module; also serves as the root (default-admin) role.
public struct ROLES has drop {}

/// Administers `TreasurerRole`. Granted to the publisher in `init`.
public struct AdminRole {}

/// Authorizes spending from the `Treasury`.
public struct TreasurerRole {}

/// One-day timelock (ms) for root-role transfer / renounce.
const DEFAULT_ADMIN_DELAY_MS: u64 = 86_400_000;

fun init(otw: ROLES, ctx: &mut TxContext) {
    let mut access = access_control::new(otw, DEFAULT_ADMIN_DELAY_MS, ctx);
    // The publisher already holds the root role (set by `new`); also grant it
    // AdminRole so it can manage the operational roles.
    access.grant_role<_, AdminRole>(ctx.sender(), ctx);
    // AdminRole administers TreasurerRole.
    access.set_role_admin<_, TreasurerRole, AdminRole>(ctx);
    transfer::public_share_object(access);
}
