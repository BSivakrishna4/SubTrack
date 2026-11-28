package com.subtrack.subscriptionservice.repository;

import com.subtrack.subscriptionservice.entity.UserBudget;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserBudgetRepository extends JpaRepository<UserBudget, Long> {
    Optional<UserBudget> findByUserId(Long userId);
    boolean existsByUserId(Long userId);
}
