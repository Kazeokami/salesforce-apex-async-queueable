@isTest
private class AccountReviewQueueableTest {

    @isTest
    static void queueableSetsBlankRatingToCold() {
        // Arrange — create Accounts with NO Rating (the job targets blank ones)
        List<Account> testAccounts = new List<Account>{
            new Account(Name = 'Cold Test 1'),
            new Account(Name = 'Cold Test 2')
        };
        insert testAccounts;

        // Act — enqueue inside start/stopTest; stopTest forces the async job to finish
        Test.startTest();
        System.enqueueJob(new AccountReviewQueueable());
        Test.stopTest();

        // Assert — confirm the job set them to 'Cold'
        List<Account> updated = [SELECT Id, Rating FROM Account WHERE Id IN :testAccounts];
        for (Account a : updated) {
            Assert.areEqual('Cold', a.Rating, 'Blank-rating account should be set to Cold by the async job');
        }
    }
}