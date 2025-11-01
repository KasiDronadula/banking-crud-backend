package net.javaguides.banking.Mapper;

import net.javaguides.banking.dto.OptionDto;
import net.javaguides.banking.dto.PollDto;
import net.javaguides.banking.entity.Poll;

import java.util.List;
import java.util.stream.Collectors;

public class PollMapper {

    public static PollDto mapToPollDto(Poll poll) {
        int totalVotes = poll.getOptions().stream()
                .mapToInt(option -> option.getVoteCount())
                .sum();

        List<OptionDto> optionDtos = poll.getOptions().stream()
                .map(option -> {
                    double percentage = totalVotes > 0 
                        ? (option.getVoteCount() * 100.0) / totalVotes 
                        : 0.0;
                    return new OptionDto(
                        option.getId(),
                        option.getOptionText(),
                        option.getVoteCount(),
                        Math.round(percentage * 100.0) / 100.0
                    );
                })
                .collect(Collectors.toList());

        return new PollDto(
            poll.getId(),
            poll.getTitle(),
            poll.getDescription(),
            poll.getCreatedDate(),
            poll.getEndDate(),
            poll.getStatus(),
            optionDtos,
            totalVotes
        );
    }
}
