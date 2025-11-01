package net.javaguides.banking.dto;

public record CastVoteRequest(
    Long pollId,
    Long optionId,
    String voterEmail,
    String voterName
) {}
