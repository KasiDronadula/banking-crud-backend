package net.javaguides.banking.service;

import net.javaguides.banking.dto.CastVoteRequest;
import net.javaguides.banking.dto.VoteDto;

public interface VoteService {
    VoteDto castVote(CastVoteRequest request);
    boolean hasVoted(Long pollId, String voterEmail);
}
