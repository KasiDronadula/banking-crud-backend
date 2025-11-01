package net.javaguides.banking.repository;

import net.javaguides.banking.entity.Poll;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface PollRepository extends JpaRepository<Poll, Long> {
    List<Poll> findByStatus(String status);
}
