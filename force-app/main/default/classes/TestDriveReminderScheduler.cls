global class TestDriveReminderScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {

        List<Test_Drive__c> testDrives = [
            SELECT Id, Name, Scheduled_Date__c,
                   Scheduled_Time__c, Test_Drive_Status__c,
                   Reminder_Sent__c, Customer__r.Email
            FROM Test_Drive__c
            WHERE Scheduled_Date__c = NEXT_N_DAYS:1
            AND Test_Drive_Status__c = 'Scheduled'
            AND Reminder_Sent__c = false
        ];

        List<Test_Drive__c> recordsToUpdate =
            new List<Test_Drive__c>();

        List<Messaging.SingleEmailMessage> emails =
            new List<Messaging.SingleEmailMessage>();

        for (Test_Drive__c td : testDrives) {

            if (td.Customer__r == null ||
                String.isBlank(td.Customer__r.Email)) {
                continue;
            }

            Messaging.SingleEmailMessage mail =
                new Messaging.SingleEmailMessage();

            mail.setToAddresses(
                new String[] { td.Customer__r.Email }
            );

            mail.setSubject('Vision Motors - Test Drive Reminder');

            mail.setPlainTextBody(
                'Dear Customer,\n\n' +
                'This is a reminder for your scheduled test drive.\n' +
                'Date: ' + td.Scheduled_Date__c +
                '\nTime: ' + td.Scheduled_Time__c +
                '\n\nThank you,\nVision Motors Team'
            );

            emails.add(mail);

            recordsToUpdate.add(new Test_Drive__c(
                Id = td.Id,
                Reminder_Sent__c = true
            ));
        }

        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
            update recordsToUpdate;
        }
    }
}