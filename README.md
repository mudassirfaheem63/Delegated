# 15 — Delegatecall (Foundry)

Assignment: Contract A, Contract B ka code **matching storage layouts**
ke saath delegatecall se chalaye. Dono contracts ki stored values ka
muqabla karo aur record karo ke delegated code ko `msg.sender` kaun
nazar aata hai.

## Analogy

Delegatecall aisa hai jaisay tum kisi dusre ki **recipe book** (B ka code)
apni **rasoi** (A ki storage) mein istemal karo. Khana tumhari rasoi mein
banta hai, dusre ki rasoi waisi ki waisi rehti hai. Aur khana banane wala
bhi tum hi ho — `msg.sender` asal user rehta hai.

Normal `call` is ke ulta hai: tum dusre ki rasoi mein ja kar khana
banwate ho, cheezein usi ki rasoi mein badalti hain, aur usay lagta hai
ke kaam tumhare contract (A) ne karwaya hai.

## Files

```text
15-delegatecall/
├── foundry.toml
├── src/
│   ├── LogicContract.sol    (Contract B — sirf code)
│   └── CallerContract.sol   (Contract A — delegatecall karta hai)
├── script/
│   └── DeployDelegatecall.s.sol
└── test/
    └── Delegatecall.t.sol
```

Koi external dependency nahi hai (forge-std bhi nahi), is liye
`forge install` ki zaroorat nahi — commands seedha chalengi.

## Storage layout (sab se zaroori baat)

Dono contracts mein pehle do variables bilkul ek jaisay order mein hain:

| Slot | LogicContract (B) | CallerContract (A) |
|---|---|---|
| 0 | `value` | `value` |
| 1 | `lastMsgSender` | `lastMsgSender` |
| 2 | — | `logicContract` |

B ka code jab A ki storage par chalta hai to wo slot 0 aur 1 likhta hai,
jo A mein bhi wohi cheezein hain. Agar order mukhtalif hota to B ka code
A ki ghalat jagah likh deta — yehi delegatecall ka sab se bara khatra hai,
aur yehi wajah hai ke UUPS proxy (assignment 16) mein storage layout ka
itna khayal rakha jata hai.

## Test command (main chala kar check kar chuka hoon: 3/3 pass)

Folder ke andar ja kar:

```bash
forge test -vv
```

Expected output:

```text
[PASS] testBothSideBySide()
[PASS] testDelegatecallWritesCallerStorage()
[PASS] testNormalCallWritesLogicStorage()
Suite result: ok. 3 passed; 0 failed
```

Teeno tests ye sabit karte hain:

1. Delegatecall ke baad `caller.value() == 42`, `logic.value() == 0`,
   aur `caller.lastMsgSender()` asal user hai.
2. Normal call ke baad `logic.value() == 7`, `caller.value() == 0`,
   aur `logic.lastMsgSender()` CallerContract ka address hai.
3. Dono ek saath chalane par dono ki storage alag alag values rakhti hai.

## Deploy command (Anvil local — main chala kar check kar chuka hoon)

**Terminal 1** mein local chain chalao aur chalne do:

```bash
anvil
```

**Terminal 2** mein is folder se deploy karo:

```bash
forge script script/DeployDelegatecall.s.sol:DeployDelegatecall --rpc-url http://127.0.0.1:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --broadcast
```

Ye Anvil ki mashhoor test private key hai (account
`0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266`), sirf local test ke liye —
asal paisay par kabhi istemal nahi karni.

Fresh Anvil par addresses yehi aayenge (main ne run karke verify kiye):

```text
logic:  0x5FbDB2315678afecb367f032d93F642f64180aa3
caller: 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512
```

## Deploy ke baad khud check karo (Cast)

```bash
RPC=http://127.0.0.1:8545
KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
LOGIC=0x5FbDB2315678afecb367f032d93F642f64180aa3
CALLER=0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512

# Delegatecall se 42 set karo
cast send $CALLER "setValueViaDelegatecall(uint256)" 42 --rpc-url $RPC --private-key $KEY

cast call $CALLER "value()(uint256)" --rpc-url $RPC          # 42
cast call $LOGIC  "value()(uint256)" --rpc-url $RPC          # 0
cast call $CALLER "lastMsgSender()(address)" --rpc-url $RPC  # 0xf39F...2266 (tum)
cast call $LOGIC  "lastMsgSender()(address)" --rpc-url $RPC  # 0x0000...0000

# Muqable ke liye normal call se 7 set karo
cast send $CALLER "setValueViaCall(uint256)" 7 --rpc-url $RPC --private-key $KEY

cast call $CALLER "value()(uint256)" --rpc-url $RPC          # ab bhi 42
cast call $LOGIC  "value()(uint256)" --rpc-url $RPC          # ab 7
cast call $LOGIC  "lastMsgSender()(address)" --rpc-url $RPC  # Caller ka address
```

## Nateeja ek table mein

|  | Delegatecall | Normal call |
|---|---|---|
| Code kis ka chala | B ka | B ka |
| Storage kis ki badli | **A ki** | **B ki** |
| `msg.sender` B ke code ko kaun nazar aaya | **Asal user** | **Contract A** |
| `address(this)` B ke code mein | A | B |

## Assignment demand checklist

- [x] A, B ka code matching storage layouts ke saath delegatecall se chalata hai
- [x] Dono contracts ki stored values ka muqabla (tests + Cast dono se)
- [x] Record hai ke delegated code ko `msg.sender` asal user nazar aata hai
- [x] `forge test` chala kar verify kiya (3/3 pass)
- [x] Anvil par deploy karke Cast se verify kiya
