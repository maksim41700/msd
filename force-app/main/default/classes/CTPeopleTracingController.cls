public with sharing class CTPeopleTracingController {
    public static List<People_Tracing__c> getTraces(String recordId) {
        return [
            SELECT
                Id,
                Name,
                Contact_Date__c,
                Contact_Type__c,
                Person_1__c,
                Person_1__r.Name,
                Person_1__r.Token__c,
                Person_1__r.Health_Status__c,
                Person_2__c,
                Person_2__r.Name,
                Person_2__r.Token__c,
                Person_2__r.Health_Status__c
            FROM People_Tracing__c
            WHERE Person_1__c = :recordId OR Person_2__c = :recordId
            ORDER BY Contact_Date__c DESC NULLS LAST
        ];
    }

    public static List<People_Tracing__c> checkDuplicates(
        List<People_Tracing__c> peopleTraces
    ) {
        List<People_Tracing__c> duplicates = new List<People_Tracing__c>();
        Set<Id> personIds = new Set<Id>();
        for (People_Tracing__c trace : peopleTraces) {
            personIds.add(trace.Person_1__c);
            personIds.add(trace.Person_2__c);
        }
        Map<Id, Set<Id>> person2IdsByPerson1Id = new Map<Id, Set<Id>>();
        List<People_Tracing__c> currentPeopleTraces = [
            SELECT Id, Person_1__c, Person_2__c
            FROM People_Tracing__c
            WHERE Person_1__c IN :personIds OR Person_2__c IN :personIds
        ];
        for (People_Tracing__c currentTrace : currentPeopleTraces) {
            if (!person2IdsByPerson1Id.containsKey(currentTrace.Person_1__c)) {
                person2IdsByPerson1Id.put(
                    currentTrace.Person_1__c,
                    new Set<Id>()
                );
            }
            person2IdsByPerson1Id.get(currentTrace.Person_1__c)
                .add(currentTrace.Person_2__c);
        }
        for (People_Tracing__c trace : peopleTraces) {
            if (
                (person2IdsByPerson1Id.containsKey(trace.Person_1__c) &&
                person2IdsByPerson1Id.get(trace.Person_1__c)
                    .contains(trace.Person_2__c)) ||
                (person2IdsByPerson1Id.containsKey(trace.Person_2__c) &&
                person2IdsByPerson1Id.get(trace.Person_2__c)
                    .contains(trace.Person_1__c))
            ) {
                duplicates.add(trace);
            }
        }
        return duplicates;
    }
}
