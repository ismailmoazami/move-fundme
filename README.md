# Move FundMe

A simple on-chain crowdfunding treasury written in Move for the Movement ecosystem. Contributors can fund the contract with `Movement` native coin; the configured treasury owner can withdraw collected funds.

## Features

- Initializes a treasury owned by the module address
- Accepts contributions in `AptosCoin`(Movement native coin)
- Records every contributor address
- Restricts withdrawals to the treasury owner
- Exposes a view function to retrieve the contributor list

## Contract

The module lives at `sources/fundme.move`:

```move
module fundme::fundme
```

The configured owner/module address is:

```text
0xdb737dffad99083f41d02f59f5d6d95501a94dca450f147ecccb9056bcc3d78c
```

### Entry functions

| Function | Who can call it | Description |
| --- | --- | --- |
| `init_treasury()` | Owner only | Creates the treasury and contributor registry. Run once before funding. |
| `fund(amount: u64)` | Any account | Withdraws `amount` of `AptosCoin` from the caller and adds it to the treasury. |
| `withdraw(amount: u64)` | Owner only | Transfers `amount` of `AptosCoin` from the treasury to the owner. |
| `get_funders()` | Anyone | View function that returns all recorded contributor addresses. |

## Prerequisites

- [Movement CLI](https://docs.movementnetwork.xyz/devs/movementcli) or an Aptos-compatible Move CLI
- A funded account for deployment and transaction fees

## Build

Clone the repository and compile the package:

```bash
git clone https://github.com/ismailmoazami/move-fundme.git
cd move-fundme
movement move compile
```

If you use the Aptos CLI instead, run:

```bash
aptos move compile
```

## Deploy and use

Publish with the account that matches the `fundme` address in `Move.toml`:

```bash
movement move publish
```

Then initialize the treasury once:

```bash
movement move run \
  --function-id <module-address>::fundme::init_treasury
```

Contribute an amount in the chain's smallest `AptosCoin` unit:

```bash
movement move run \
  --function-id <module-address>::fundme::fund \
  --args u64:<amount>
```

The owner can withdraw funds with:

```bash
movement move run \
  --function-id <module-address>::fundme::withdraw \
  --args u64:<amount>
```

Replace `<module-address>` with the published module address and `<amount>` with the desired integer amount.

## Project structure

```text
.
├── Move.toml            # Package metadata, owner address, and dependencies
└── sources/
    └── fundme.move      # FundMe module
```

## Notes

- Each funding transaction appends the sender's address to the list, so repeat contributors appear more than once.
- The contract does not enforce a funding goal, deadline, or per-user contribution limit.
- This is an educational example. Review and test thoroughly before using it with meaningful funds.

## License

No license has been specified yet. Add a `LICENSE` file before distributing or accepting outside contributions.
