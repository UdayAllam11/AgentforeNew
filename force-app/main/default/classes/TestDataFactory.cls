/**
 * Centralized factory for test data. Bulk methods create multiple records;
 * single-record methods delegate to bulk.
 */
@isTest
public class TestDataFactory {

    public static List<Project__c> createProjects(Integer count, Boolean doInsert) {
        List<Project__c> projects = new List<Project__c>();
        for (Integer i = 0; i < count; i++) {
            projects.add(new Project__c(
                Name = 'Test Project ' + i,
                Product_ID__c = 'PROD-' + i,
                // Deliberately stale; the trigger must overwrite it with today.
                Project_Date__c = Date.today().addDays(-30)
            ));
        }
        if (doInsert) {
            insert projects;
        }
        return projects;
    }

    public static Project__c createProject(Boolean doInsert) {
        return createProjects(1, doInsert)[0];
    }
}
