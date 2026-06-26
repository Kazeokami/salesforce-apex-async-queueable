public class AccountReviewQueueable implements Queueable {
    public void execute(QueueableContext context) {
        // Query up to 200 Accounts with no Rating, default them to 'Cold'
        List<Account> accounts = [SELECT Id, Rating FROM Account WHERE Rating = null LIMIT 200];
        for (Account a : accounts) {
            a.Rating = 'Cold';
        }
        update accounts;
        System.debug('Async updated ' + accounts.size() + ' accounts to Cold');
    }
}