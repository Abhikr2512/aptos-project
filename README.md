/// View function to get information about a debate topic
/// @param debate_owner: Address of the debate creator
/// @return topic: The debate topic/question
/// @return votes_for: Number of supporting votes
/// @return votes_against: Number of opposing votes
/// @return total_stake: Total APT staked on the topic
/// @return is_active: Whether the debate is still active
public fun get_debate_info(debate_owner: address): 
    (vector<u8>, u64, u64, u64, bool) acquires DebateTopic {
    let debate = borrow_global<DebateTopic>(debate_owner);
    (
        debate.topic,
        debate.votes_for,
        debate.votes_against,
        debate.total_stake,
        debate.is_active
    )
}
