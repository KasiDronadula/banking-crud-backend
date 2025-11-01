package net.javaguides.banking.repository;

import net.javaguides.banking.entity.Vote;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface VoteRepository extends JpaRepository<Vote, Long> {
    Optional<Vote> findByVoterEmailAndPollId(String voterEmail, Long pollId);
    boolean existsByVoterEmailAndPollId(String voterEmail, Long pollId);
}
