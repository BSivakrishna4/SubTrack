package com.subtrack.subscriptionservice.dto;

import java.math.BigDecimal;

public class SubscriptionAnalyticsDto {

    private BigDecimal monthlySpend;
    private BigDecimal annualProjection;
    private BigDecimal monthlyBudget;
    private Double budgetUsedPercentage;
    private BigDecimal remainingBudget;
    private boolean overBudget;
    private int activeSubscriptionsCount;

    public SubscriptionAnalyticsDto() {
    }

    public SubscriptionAnalyticsDto(BigDecimal monthlySpend, BigDecimal annualProjection, BigDecimal monthlyBudget,
                                    Double budgetUsedPercentage, BigDecimal remainingBudget, boolean overBudget,
                                    int activeSubscriptionsCount) {
        this.monthlySpend = monthlySpend;
        this.annualProjection = annualProjection;
        this.monthlyBudget = monthlyBudget;
        this.budgetUsedPercentage = budgetUsedPercentage;
        this.remainingBudget = remainingBudget;
        this.overBudget = overBudget;
        this.activeSubscriptionsCount = activeSubscriptionsCount;
    }

    public BigDecimal getMonthlySpend() {
        return monthlySpend;
    }

    public void setMonthlySpend(BigDecimal monthlySpend) {
        this.monthlySpend = monthlySpend;
    }

    public BigDecimal getAnnualProjection() {
        return annualProjection;
    }

    public void setAnnualProjection(BigDecimal annualProjection) {
        this.annualProjection = annualProjection;
    }

    public BigDecimal getMonthlyBudget() {
        return monthlyBudget;
    }

    public void setMonthlyBudget(BigDecimal monthlyBudget) {
        this.monthlyBudget = monthlyBudget;
    }

    public Double getBudgetUsedPercentage() {
        return budgetUsedPercentage;
    }

    public void setBudgetUsedPercentage(Double budgetUsedPercentage) {
        this.budgetUsedPercentage = budgetUsedPercentage;
    }

    public BigDecimal getRemainingBudget() {
        return remainingBudget;
    }

    public void setRemainingBudget(BigDecimal remainingBudget) {
        this.remainingBudget = remainingBudget;
    }

    public boolean isOverBudget() {
        return overBudget;
    }

    public void setOverBudget(boolean overBudget) {
        this.overBudget = overBudget;
    }

    public int getActiveSubscriptionsCount() {
        return activeSubscriptionsCount;
    }

    public void setActiveSubscriptionsCount(int activeSubscriptionsCount) {
        this.activeSubscriptionsCount = activeSubscriptionsCount;
    }
}
