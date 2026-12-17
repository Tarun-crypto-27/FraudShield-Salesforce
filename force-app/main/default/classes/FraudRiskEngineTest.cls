@isTest
private class FraudRiskEngineTest {

    @isTest
    static void testFraudDetection() {

        Account customer = new Account(
            Name = 'Test Customer'
        );
        insert customer;

        List<Transaction__c> transactions =
            new List<Transaction__c>();

        transactions.add(new Transaction__c(
            Customer__c = customer.Id,
            Amount__c = 1500,
            Payment_Method__c = 'UPI',
            International_Transaction__c = false,
            Transaction_Date__c = System.now(),
            Transaction_Status__c = 'Pending'
        ));

        transactions.add(new Transaction__c(
            Customer__c = customer.Id,
            Amount__c = 15000,
            Payment_Method__c = 'UPI',
            International_Transaction__c = false,
            Transaction_Date__c = System.now(),
            Transaction_Status__c = 'Pending'
        ));

        transactions.add(new Transaction__c(
            Customer__c = customer.Id,
            Amount__c = 60000,
            Payment_Method__c = 'Debit Card',
            International_Transaction__c = false,
            Transaction_Date__c = System.now(),
            Transaction_Status__c = 'Pending'
        ));

        transactions.add(new Transaction__c(
            Customer__c = customer.Id,
            Amount__c = 75000,
            Payment_Method__c = 'Credit Card',
            International_Transaction__c = true,
            Transaction_Date__c = System.now(),
            Transaction_Status__c = 'Pending'
        ));

        Test.startTest();
        insert transactions;
        Test.stopTest();

        Map<Id, Transaction__c> results =
            new Map<Id, Transaction__c>([
                SELECT Id, Risk_Score__c, Risk_Level__c,
                       Transaction_Status__c
                FROM Transaction__c
                WHERE Id IN :transactions
            ]);

        System.assertEquals(
            'Low',
            results.get(transactions[0].Id).Risk_Level__c
        );

        System.assertEquals(
            'Medium',
            results.get(transactions[1].Id).Risk_Level__c
        );

        System.assertEquals(
            'High',
            results.get(transactions[2].Id).Risk_Level__c
        );

        System.assertEquals(
            'Critical',
            results.get(transactions[3].Id).Risk_Level__c
        );

        System.assertEquals(
            100,
            results.get(transactions[3].Id).Risk_Score__c
        );

        System.assertEquals(
            'Flagged',
            results.get(transactions[3].Id).Transaction_Status__c
        );

        List<Fraud_Alert__c> alerts = [
            SELECT Id, Case__c, Assigned_Investigator__c
            FROM Fraud_Alert__c
            WHERE Transaction__c IN :transactions
        ];

        System.assertEquals(2, alerts.size());

        for (Fraud_Alert__c alert : alerts) {
            System.assertNotEquals(null, alert.Case__c);
            System.assertNotEquals(
                null, alert.Assigned_Investigator__c
            );
        }

        Integer investigationCount = [
            SELECT COUNT()
            FROM Investigation__c
            WHERE Fraud_Alert__c IN :alerts
        ];

        System.assertEquals(2, investigationCount);
    }
}