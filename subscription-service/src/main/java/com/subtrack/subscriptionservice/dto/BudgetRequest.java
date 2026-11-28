package com.subtrack.subscriptionservice.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;

public class BudgetRequest {

    @NotNull(message = "Monthly budget is required")
    @DecimalMin(value = "0.01", inclusive = true, message = "Monthly budget must be a positive number greater than 0")
    private BigDecimal monthlyBudget;

    public BudgetRequest() {
    }

    public BudgetRequest(BigDecimal monthlyBudget) {
        this.monthlyBudget = monthlyBudget;
    }

    public BigDecimal getMonthlyBudget() {
        return monthlyBudget;
    }

    public void setMonthlyBudget(BigDecimal monthlyBudget) {
        this.monthlyBudget = monthlyBudget;
    }
}
