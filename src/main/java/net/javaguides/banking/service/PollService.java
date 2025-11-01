package net.javaguides.banking.service;

import net.javaguides.banking.dto.CreatePollRequest;
import net.javaguides.banking.dto.PollDto;

import java.util.List;

public interface PollService {
    PollDto createPoll(CreatePollRequest request);
    PollDto getPollById(Long id);
    List<PollDto> getAllPolls();
    List<PollDto> getActivePolls();
    PollDto closePoll(Long id);
    void deletePoll(Long id);
}
