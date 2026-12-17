trigger TransactionTrigger on Transaction__c (
    before insert,
    after insert
) {
    if (Trigger.isBefore) {
        FraudRiskEngine.calculateRisk(Trigger.new);
    }

    if (Trigger.isAfter) {
        FraudRiskEngine.createAlerts(Trigger.new);
    }
}