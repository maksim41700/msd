public with sharing class CTPersonController {
    private static final String MD5 = 'MD5';
    private static final String PERCENT = '%';

    /**
     * Generates a token from a mobile number by computing the MD5 digest of the trimmed input
     * and returning the result as a Base64-encoded string.
     *
     * @param mobileNo The mobile number to hash. Leading and trailing whitespace will be removed before hashing.
     * @return Base64-encoded MD5 digest of the trimmed mobile number.
     */
    public static String getToken(String mobileNo) {
        Blob value = Blob.valueOf(mobileNo.trim());
        Blob md5 = Crypto.generateDigest(MD5, value);
        return EncodingUtil.base64Encode(md5);
    }

    public static List<Person__c> getRecentHealthChanges() {
        return [
            SELECT
                Id,
                Name,
                Health_Status__c,
                Mobile__c,
                Status_Update_Date__c,
                Token__c
            FROM Person__c
            ORDER BY Status_Update_Date__c DESC NULLS LAST
            LIMIT 100
        ];
    }

    public static List<Person__c> searchPeople(String searchTerm) {
        searchTerm = searchTerm + PERCENT;
        return [
            SELECT
                Id,
                Name,
                Health_Status__c,
                Mobile__c,
                Status_Update_Date__c,
                Token__c
            FROM Person__c
            WHERE
                Name LIKE :searchTerm
                OR Mobile__c LIKE :searchTerm
                OR Token__c LIKE :searchTerm
            ORDER BY Status_Update_Date__c DESC NULLS LAST
        ];
    }

    public static Person__c getPersonById(String personId) {
        List<Person__c> people = [
            SELECT
                Id,
                Name,
                Health_Status__c,
                Mobile__c,
                Status_Update_Date__c,
                Token__c
            FROM Person__c
            WHERE Id = :personId
            LIMIT 1
        ];
        return people.isEmpty() ? null : people[0];
    }

    public static Map<String, Integer> getHealthStatusCount() {
        Map<String, Integer> numberOfPersonByHealthStatus = new Map<String, Integer>();
        for (AggregateResult ar : [
            SELECT Health_Status__c, COUNT(Id) NumberOfPerson
            FROM Person__c
            GROUP BY Health_Status__c
        ])    {
            String healthStatus = String.valueOf(ar.get('Health_Status__c'));
            Integer count = Integer.valueOf(ar.get('NumberOfPerson'));
            numberOfPersonByHealthStatus.put(healthStatus, count);
        }
        return numberOfPersonByHealthStatus;
    }
}
