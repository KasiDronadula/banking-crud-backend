package net.javaguides.banking.dto;

public record OptionDto(
    Long id,
    String optionText,
    Integer voteCount,
    Double percentage
) {}
