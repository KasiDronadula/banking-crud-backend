package net.javaguides.banking.service.impl;

import net.javaguides.banking.Mapper.VoteMapper;
import net.javaguides.banking.dto.CastVoteRequest;
import net.javaguides.banking.dto.VoteDto;
import net.javaguides.banking.entity.Option;
import net.javaguides.banking.entity.Poll;
import net.javaguides.banking.entity.Vote;
import net.javaguides.banking.exception.AccountException;
import net.javaguides.banking.repository.OptionRepository;
import net.javaguides.banking.repository.PollRepository;
import net.javaguides.banking.repository.VoteRepository;
import net.javaguides.banking.service.VoteService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;

@Service
public class VoteServiceImpl implements VoteService {

    private final VoteRepository voteRepository;
    private final PollRepository pollRepository;
    private final OptionRepository optionRepository;

    public VoteServiceImpl(VoteRepository voteRepository, 
                          PollRepository pollRepository,
                          OptionRepository optionRepository) {
        this.voteRepository = voteRepository;
        this.pollRepository = pollRepository;
        this.optionRepository = optionRepository;
    }

    @Override
    @Transactional
    public VoteDto castVote(CastVoteRequest request) {
        Poll poll = pollRepository.findById(request.pollId())
                .orElseThrow(() -> new AccountException("Poll does not exist"));

        if (!"ACTIVE".equals(poll.getStatus())) {
            throw new AccountException("Poll is not active");
        }

        if (poll.getEndDate() != null && LocalDateTime.now().isAfter(poll.getEndDate())) {
            throw new AccountException("Poll has ended");
        }

        if (voteRepository.existsByVoterEmailAndPollId(request.voterEmail(), request.pollId())) {
            throw new AccountException("You have already voted in this poll");
        }

        Option option = optionRepository.findById(request.optionId())
                .orElseThrow(() -> new AccountException("Option does not exist"));

        Vote vote = new Vote();
        vote.setVoterEmail(request.voterEmail());
        vote.setVoterName(request.voterName());
        vote.setOption(option);
        vote.setPoll(poll);
        vote.setVotedAt(LocalDateTime.now());

        option.setVoteCount(option.getVoteCount() + 1);
        optionRepository.save(option);

        Vote savedVote = voteRepository.save(vote);
        return VoteMapper.mapToVoteDto(savedVote);
    }

    @Override
    public boolean hasVoted(Long pollId, String voterEmail) {
        return voteRepository.existsByVoterEmailAndPollId(voterEmail, pollId);
    }
}
