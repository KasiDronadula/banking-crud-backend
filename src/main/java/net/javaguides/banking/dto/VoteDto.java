package net.javaguides.banking.dto;

import java.time.LocalDateTime;

public record VoteDto(
    Long id,
    String voterEmail,
    String voterName,
    Long optionId,
    Long pollId,
    LocalDateTime votedAt
) {}
