package net.javaguides.banking.service.impl;

import net.javaguides.banking.Mapper.PollMapper;
import net.javaguides.banking.dto.CreatePollRequest;
import net.javaguides.banking.dto.PollDto;
import net.javaguides.banking.entity.Option;
import net.javaguides.banking.entity.Poll;
import net.javaguides.banking.exception.AccountException;
import net.javaguides.banking.repository.PollRepository;
import net.javaguides.banking.service.PollService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class PollServiceImpl implements PollService {

    private final PollRepository pollRepository;

    public PollServiceImpl(PollRepository pollRepository) {
        this.pollRepository = pollRepository;
    }

    @Override
    @Transactional
    public PollDto createPoll(CreatePollRequest request) {
        Poll poll = new Poll();
        poll.setTitle(request.title());
        poll.setDescription(request.description());
        poll.setCreatedDate(LocalDateTime.now());
        poll.setEndDate(request.endDate());
        poll.setStatus("ACTIVE");

        for (String optionText : request.options()) {
            Option option = new Option();
            option.setOptionText(optionText);
            option.setVoteCount(0);
            option.setPoll(poll);
            poll.getOptions().add(option);
        }

        Poll savedPoll = pollRepository.save(poll);
        return PollMapper.mapToPollDto(savedPoll);
    }

    @Override
    public PollDto getPollById(Long id) {
        Poll poll = pollRepository.findById(id)
                .orElseThrow(() -> new AccountException("Poll does not exist"));
        return PollMapper.mapToPollDto(poll);
    }

    @Override
    public List<PollDto> getAllPolls() {
        List<Poll> polls = pollRepository.findAll();
        return polls.stream()
                .map(PollMapper::mapToPollDto)
                .collect(Collectors.toList());
    }

    @Override
    public List<PollDto> getActivePolls() {
        List<Poll> polls = pollRepository.findByStatus("ACTIVE");
        return polls.stream()
                .map(PollMapper::mapToPollDto)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public PollDto closePoll(Long id) {
        Poll poll = pollRepository.findById(id)
                .orElseThrow(() -> new AccountException("Poll does not exist"));
        poll.setStatus("CLOSED");
        Poll savedPoll = pollRepository.save(poll);
        return PollMapper.mapToPollDto(savedPoll);
    }

    @Override
    @Transactional
    public void deletePoll(Long id) {
        Poll poll = pollRepository.findById(id)
                .orElseThrow(() -> new AccountException("Poll does not exist"));
        pollRepository.deleteById(id);
    }
}
