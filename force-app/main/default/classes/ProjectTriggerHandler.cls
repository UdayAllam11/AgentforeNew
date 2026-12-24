/**
 * Handles Project__c trigger events: stamps the project date on creation and
 * emails a notification for each newly created project.
 */
public with sharing class ProjectTriggerHandler {

    @TestVisible
    private static final String EMAIL_SUBJECT_PREFIX = 'New Project Created: ';

    /**
     * Sets Project_Date__c to today for every project being created.
     *
     * @param newProjects Projects being inserted (Trigger.new)
     */
    public void beforeInsert(List<Project__c> newProjects) {
        if (newProjects == null || newProjects.isEmpty()) {
            return;
        }
        Date today = Date.today();
        for (Project__c project : newProjects) {
            project.Project_Date__c = today;
        }
    }

    /**
     * Sends one notification email per newly created project, in a single
     * sendEmail call, to the address held in the Project_Notification_Email label.
     *
     * @param newProjects Projects that were inserted (Trigger.new)
     */
    public void afterInsert(List<Project__c> newProjects) {
        if (newProjects == null || newProjects.isEmpty()) {
            return;
        }
        String recipient = Label.Project_Notification_Email;
        if (String.isBlank(recipient)) {
            return;
        }

        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (Project__c project : newProjects) {
            emails.add(buildEmail(project, recipient));
        }

        // Partial success so a mail failure never blocks the project insert.
        List<Messaging.SendEmailResult> results = Messaging.sendEmail(emails, false);
        for (Messaging.SendEmailResult result : results) {
            if (!result.isSuccess()) {
                System.debug(LoggingLevel.ERROR,
                    'Project notification email failed: ' + result.getErrors()[0].getMessage());
            }
        }
    }

    private Messaging.SingleEmailMessage buildEmail(Project__c project, String recipient) {
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new List<String>{ recipient });
        email.setSaveAsActivity(false);
        email.setSubject(EMAIL_SUBJECT_PREFIX + project.Name);
        email.setPlainTextBody(
            'A new project has been created.\n\n' +
            'Project Name: ' + project.Name + '\n' +
            'Project Number: ' + project.Project_Number__c + '\n' +
            'Project Date: ' + project.Project_Date__c.format() + '\n' +
            'Product ID: ' + (project.Product_ID__c ?? '')
        );
        return email;
    }
}
