package net.javaguides.banking.Mapper;

import net.javaguides.banking.dto.VoteDto;
import net.javaguides.banking.entity.Vote;

public class VoteMapper {

    public static VoteDto mapToVoteDto(Vote vote) {
        return new VoteDto(
            vote.getId(),
            vote.getVoterEmail(),
            vote.getVoterName(),
            vote.getOption().getId(),
            vote.getPoll().getId(),
            vote.getVotedAt()
        );
    }
}
