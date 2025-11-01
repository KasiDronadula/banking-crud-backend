package net.javaguides.banking.repository;

import net.javaguides.banking.entity.Option;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OptionRepository extends JpaRepository<Option, Long> {
}
