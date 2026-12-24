/**
 * Tests for ProjectTrigger / ProjectTriggerHandler.
 */
@isTest
private class ProjectTriggerHandlerTest {

    @isTest
    static void shouldSetProjectDateToToday_WhenProjectInserted() {
        // Given
        Project__c project = TestDataFactory.createProject(false);

        // When
        Test.startTest();
        insert project;
        Test.stopTest();

        // Then
        Project__c saved = [SELECT Project_Date__c FROM Project__c WHERE Id = :project.Id LIMIT 1];
        Assert.areEqual(Date.today(), saved.Project_Date__c, 'Project date should be set to today on create');
    }

    @isTest
    static void shouldSendOneEmail_WhenProjectInserted() {
        // Given
        Project__c project = TestDataFactory.createProject(false);

        // When
        Test.startTest();
        insert project;
        Integer emailInvocations = Limits.getEmailInvocations();
        Test.stopTest();

        // Then
        Assert.areEqual(1, emailInvocations, 'One sendEmail call should be made for the new project');
    }

    @isTest
    static void shouldSetDateAndBatchEmails_WhenBulkInserted() {
        // Given
        List<Project__c> projects = TestDataFactory.createProjects(251, false);

        // When
        Test.startTest();
        insert projects;
        Integer emailInvocations = Limits.getEmailInvocations();
        Test.stopTest();

        // Then
        // Triggers run in chunks of 200, so 251 records means 2 chunks and 2 sendEmail calls.
        Assert.areEqual(2, emailInvocations, 'One sendEmail call should be made per 200-record trigger chunk');
        Integer wrongDates = [SELECT COUNT() FROM Project__c WHERE Project_Date__c != :Date.today()];
        Assert.areEqual(0, wrongDates, 'Every project date should be today');
        Integer total = [SELECT COUNT() FROM Project__c];
        Assert.areEqual(251, total, 'All 251 projects should be inserted');
    }

    @isTest
    static void shouldNotSendEmail_WhenProjectUpdated() {
        // Given
        Project__c project = TestDataFactory.createProject(true);
        project.Product_ID__c = 'CHANGED';

        // When
        Test.startTest();
        update project;
        Integer emailInvocations = Limits.getEmailInvocations();
        Test.stopTest();

        // Then
        Assert.areEqual(0, emailInvocations, 'Updates should not trigger a notification');
    }

    @isTest
    static void shouldDoNothing_WhenListEmpty() {
        // Given
        ProjectTriggerHandler handler = new ProjectTriggerHandler();

        // When
        Test.startTest();
        handler.beforeInsert(new List<Project__c>());
        handler.afterInsert(null);
        Integer emailInvocations = Limits.getEmailInvocations();
        Test.stopTest();

        // Then
        Assert.areEqual(0, emailInvocations, 'No email should be sent for empty input');
    }
}
