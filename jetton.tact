
import "@stdlib/ownable";

// Custom payload message defining a standard Jetton transfer
message(0x0f8a7ea5) TokenTransfer {
    query_id: Int as uint64;
    amount: Int as coins;
    destination: Address;
    response_destination: Address;
    custom_payload: Cell?;
    forward_ton_amount: Int as coins;
    forward_payload: Slice as remaining;
}

message(0x178d4510) TokenTransferInternal {
    query_id: Int as uint64;
    amount: Int as coins;
    from: Address;
    response_destination: Address;
    forward_ton_amount: Int as coins;
    forward_payload: Slice as remaining;
}

/**
 * @title JettonMaster
 * @notice The master structural coordinate contract for controlling total supply and minting permissions.
 */
contract JettonMaster with Ownable {
    owner: Address;
    total_supply: Int as coins;
    mintable: Bool;
    content: Cell;

    init(owner: Address, content: Cell) {
        self.owner = owner;
        self.total_supply = 0;
        self.mintable = true;
        self.content = content;
    }

    // Fix: Changed from a specific "Mint: 100" string to a generic "Mint" 
    // and corrected the supply update logic.
    receive("Mint") {
        self.requireOwner();
        require(self.mintable, "Token generation phase has ended");
        
        // Use the sent value as the amount of tokens to mint (1 TON = 1 Token)
        let amount: Int = context().value;
        self.total_supply = self.total_supply + amount;
        
        // In a real TEP-74 implementation, this would trigger a message to 
        // the JettonWallet of the receiver to mint the tokens there.
        send(SendParameters {
            to: self.owner,
            value: 0,
            mode: SendPayGasSeparately,
            body: "Minted".asComment()
        });
    }
}
