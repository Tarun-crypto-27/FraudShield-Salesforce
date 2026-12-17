public class FraudRiskEngine {

    public static void calculateRisk(List<Transaction__c> transactions) {

        for (Transaction__c txn : transactions) {

            Integer score = 0;

            if (txn.Amount__c >= 50000) {
                score += 50;
            } else if (txn.Amount__c >= 10000) {
                score += 25;
            }

            if (txn.International_Transaction__c == true) {
                score += 40;
            }

            if (txn.Payment_Method__c == 'Credit Card' ||
                txn.Payment_Method__c == 'Debit Card') {
                score += 10;
            }

            txn.Risk_Score__c = score;

            if (score >= 80) {
                txn.Risk_Level__c = 'Critical';
            } else if (score >= 60) {
                txn.Risk_Level__c = 'High';
            } else if (score >= 25) {
                txn.Risk_Level__c = 'Medium';
            } else {
                txn.Risk_Level__c = 'Low';
            }

            if (score >= 60) {
                txn.Transaction_Status__c = 'Flagged';
            }
        }
    }

    public static void createAlerts(List<Transaction__c> transactions) {

        List<Transaction__c> flagged = new List<Transaction__c>();
        List<Case> cases = new List<Case>();
        List<Fraud_Alert__c> alerts = new List<Fraud_Alert__c>();
        List<Investigation__c> investigations =
            new List<Investigation__c>();

        Id investigatorId = UserInfo.getUserId();

        for (Transaction__c txn : transactions) {

            if (txn.Risk_Score__c >= 60) {

                flagged.add(txn);

                cases.add(new Case(
                    Subject = 'Fraud Investigation - ' + txn.Name,
                    AccountId = txn.Customer__c,
                    Status = 'New',
                    Origin = 'Web',
                    Priority = 'High',
                    OwnerId = investigatorId,
                    Description = 'Risk score: ' + txn.Risk_Score__c
                ));
            }
        }

        if (cases.isEmpty()) {
            return;
        }

        insert cases;

        for (Integer i = 0; i < flagged.size(); i++) {

            Transaction__c txn = flagged[i];

            alerts.add(new Fraud_Alert__c(
                Transaction__c = txn.Id,
                Case__c = cases[i].Id,
                Risk_Score__c = txn.Risk_Score__c,
                Risk_Level__c = txn.Risk_Level__c,
                Alert_Reason__c = 'Suspicious transaction detected by risk engine',
                Alert_Date__c = System.now(),
                Alert_Status__c = 'Assigned',
                Assigned_Investigator__c = investigatorId
            ));
        }

        insert alerts;

        for (Fraud_Alert__c alert : alerts) {

            investigations.add(new Investigation__c(
                Fraud_Alert__c = alert.Id,
                Investigator__c = investigatorId,
                Investigation_Status__c = 'Pending',
                Investigation_Date__c = System.now(),
                Investigation_Result__c = 'Pending'
            ));
        }

        insert investigations;
    }
}