package net.javaguides.banking.controller;

import net.javaguides.banking.dto.CastVoteRequest;
import net.javaguides.banking.dto.VoteDto;
import net.javaguides.banking.service.VoteService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/votes")
@CrossOrigin(origins = "*")
public class VoteController {

    private final VoteService voteService;

    public VoteController(VoteService voteService) {
        this.voteService = voteService;
    }

    @PostMapping
    public ResponseEntity<VoteDto> castVote(@RequestBody CastVoteRequest request) {
        VoteDto voteDto = voteService.castVote(request);
        return new ResponseEntity<>(voteDto, HttpStatus.CREATED);
    }

    @GetMapping("/check")
    public ResponseEntity<Map<String, Boolean>> checkIfVoted(
            @RequestParam Long pollId,
            @RequestParam String voterEmail) {
        boolean hasVoted = voteService.hasVoted(pollId, voterEmail);
        return ResponseEntity.ok(Map.of("hasVoted", hasVoted));
    }
}
