module MyModule::DebateOracle {
    
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    /// Struct representing a debate topic with voting mechanism
    struct DebateTopic has store, key {
        topic: vector<u8>,      // The debate topic/question
        votes_for: u64,         // Number of votes supporting the topic
        votes_against: u64,     // Number of votes opposing the topic
        total_stake: u64,       // Total APT tokens staked on this topic
        is_active: bool,        // Whether the debate is still active
    }

    /// Error codes
    const E_DEBATE_NOT_ACTIVE: u64 = 1;
    const E_INSUFFICIENT_STAKE: u64 = 2;

    /// Function to create a new debate topic
    /// @param creator: The account creating the debate
    /// @param topic: The debate topic/question as bytes
    public fun create_debate_topic(creator: &signer, topic: vector<u8>) {
        let debate = DebateTopic {
            topic,
            votes_for: 0,
            votes_against: 0,
            total_stake: 0,
            is_active: true,
        };
        move_to(creator, debate);
    }

    /// Function to vote on a debate topic with APT stake
    /// @param voter: The account voting
    /// @param debate_owner: Address of the debate creator
    /// @param vote_for: true for supporting, false for opposing
    /// @param stake_amount: Amount of APT to stake on the vote
    public fun vote_on_debate(
        voter: &signer, 
        debate_owner: address, 
        vote_for: bool, 
        stake_amount: u64
    ) acquires DebateTopic {
        let debate = borrow_global_mut<DebateTopic>(debate_owner);
        
        // Check if debate is still active
        assert!(debate.is_active, E_DEBATE_NOT_ACTIVE);
        assert!(stake_amount > 0, E_INSUFFICIENT_STAKE);

        // Transfer stake from voter to debate owner
        let stake = coin::withdraw<AptosCoin>(voter, stake_amount);
        coin::deposit<AptosCoin>(debate_owner, stake);

        // Update vote counts and total stake
        if (vote_for) {
            debate.votes_for = debate.votes_for + 1;
        } else {
            debate.votes_against = debate.votes_against + 1;
        };
        
        debate.total_stake = debate.total_stake + stake_amount;
    }
}