/**
 * Routes Project__c trigger events to ProjectTriggerHandler.
 */
trigger ProjectTrigger on Project__c (before insert, after insert) {
    ProjectTriggerHandler handler = new ProjectTriggerHandler();

    if (Trigger.isBefore && Trigger.isInsert) {
        handler.beforeInsert(Trigger.new);
    } else if (Trigger.isAfter && Trigger.isInsert) {
        handler.afterInsert(Trigger.new);
    }
}
