package net.javaguides.banking.dto;

import java.time.LocalDateTime;
import java.util.List;

public record CreatePollRequest(
    String title,
    String description,
    LocalDateTime endDate,
    List<String> options
) {}
