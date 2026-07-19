module fundme::fundme {
    use std::signer; 
    use std::vector;
    use aptos_framework::coin::{Self, Coin};
    use aptos_framework::aptos_coin::AptosCoin;

    const E_ZERO_VALUE: u64 = 1;
    const E_NOT_OWNER: u64 = 2;

    struct Treasury has key {
        coins: Coin<AptosCoin>
    }

    struct FundMeData has key {
        funders: vector<address>
    }

    public entry fun init_treasury(account: &signer) {
        let addr = signer::address_of(account);
        assert!(addr == @fundme, E_NOT_OWNER);
        
        move_to<Treasury>(account, Treasury { coins: coin::zero<AptosCoin>() });
        move_to<FundMeData>(account, FundMeData { funders: vector::empty() });
    }

    public entry fun fund(depositer: &signer, amount: u64) acquires Treasury, FundMeData {
        assert!(amount > 0, E_ZERO_VALUE);

        let user_coin = coin::withdraw<AptosCoin>(depositer, amount);

        let treasury = borrow_global_mut<Treasury>(@fundme);
        coin::merge(&mut treasury.coins, user_coin);
        let funder_addr = signer::address_of(depositer);
        let fundme_data = borrow_global_mut<FundMeData>(@fundme);
        vector::push_back(&mut fundme_data.funders, funder_addr);   
    }

    public entry fun withdraw(treasury_owner: &signer, amount: u64) acquires Treasury {
        let addr = signer::address_of(treasury_owner);
        assert!(addr == @fundme, E_NOT_OWNER);

        let treasury = borrow_global_mut<Treasury>(@fundme);
        let split_coin = coin::extract(&mut treasury.coins, amount);

        let receiver_addr = signer::address_of(treasury_owner);
        coin::deposit<AptosCoin>(receiver_addr, split_coin);
    }

    #[view]
    public fun get_funders(): vector<address> acquires FundMeData {
        let fundme_data = borrow_global<FundMeData>(@fundme);
        *&fundme_data.funders 
    }
}