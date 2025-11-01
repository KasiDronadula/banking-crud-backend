package net.javaguides.banking.controller;

import net.javaguides.banking.dto.CreatePollRequest;
import net.javaguides.banking.dto.PollDto;
import net.javaguides.banking.service.PollService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/polls")
@CrossOrigin(origins = "*")
public class PollController {

    private final PollService pollService;

    public PollController(PollService pollService) {
        this.pollService = pollService;
    }

    @PostMapping
    public ResponseEntity<PollDto> createPoll(@RequestBody CreatePollRequest request) {
        PollDto pollDto = pollService.createPoll(request);
        return new ResponseEntity<>(pollDto, HttpStatus.CREATED);
    }

    @GetMapping("/{id}")
    public ResponseEntity<PollDto> getPollById(@PathVariable Long id) {
        PollDto pollDto = pollService.getPollById(id);
        return ResponseEntity.ok(pollDto);
    }

    @GetMapping
    public ResponseEntity<List<PollDto>> getAllPolls() {
        List<PollDto> polls = pollService.getAllPolls();
        return ResponseEntity.ok(polls);
    }

    @GetMapping("/active")
    public ResponseEntity<List<PollDto>> getActivePolls() {
        List<PollDto> polls = pollService.getActivePolls();
        return ResponseEntity.ok(polls);
    }

    @PutMapping("/{id}/close")
    public ResponseEntity<PollDto> closePoll(@PathVariable Long id) {
        PollDto pollDto = pollService.closePoll(id);
        return ResponseEntity.ok(pollDto);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<String> deletePoll(@PathVariable Long id) {
        pollService.deletePoll(id);
        return ResponseEntity.ok("Poll deleted successfully");
    }
}
