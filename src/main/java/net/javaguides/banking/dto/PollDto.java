package net.javaguides.banking.dto;

import java.time.LocalDateTime;
import java.util.List;

public record PollDto(
    Long id,
    String title,
    String description,
    LocalDateTime createdDate,
    LocalDateTime endDate,
    String status,
    List<OptionDto> options,
    Integer totalVotes
) {}
