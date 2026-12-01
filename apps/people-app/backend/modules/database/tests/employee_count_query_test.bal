// Copyright (c) 2026 WSO2 LLC. (https://www.wso2.com).
//
// WSO2 LLC. licenses this file to you under the Apache License,
// Version 2.0 (the "License"); you may not use this file except
// in compliance with the License.
// You may obtain a copy of the License at
//
// http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing,
// software distributed under the License is distributed on an
// "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
// KIND, either express or implied.  See the License for the
// specific language governing permissions and limitations
// under the License.

import ballerina/sql;
import ballerina/test;

# The part of a list query that counts an entity's employees, from its COUNT up to the
# column it fills, or "" when the query has no such count.
#
# + query - List query to search
# + return - SQL text of the count
isolated function employeeCountSql(sql:ParameterizedQuery query) returns string {
    string text = sqlText(query);
    int? countAt = text.indexOf("COUNT(*)");
    int? columnAt = text.indexOf("AS active_employee_count");
    if countAt is () || columnAt is () || columnAt < countAt {
        return "";
    }
    return text.substring(countAt, columnAt);
}

@test:Config {}
isolated function testMasterDataCountsWhoTheDeactivationCheckCounts() {
    // Deactivating is refused while active employees or new joiners remain, so the count
    // shown beside each entity includes both; otherwise a 0 could be refused on save.
    map<sql:ParameterizedQuery> queries = {
        "business units": getBusinessUnitsQuery(),
        "teams": getTeamsQuery(),
        "sub teams": getSubTeamsQuery(),
        "units": getUnitsQuery(),
        "organization structure": getCompanyOrgChartStructureQuery(),
        "career functions": getCareerFunctionsQuery(),
        "designations": getDesignationsQuery()
    };
    foreach [string, sql:ParameterizedQuery] [name, query] in queries.entries() {
        string count = employeeCountSql(query);
        test:assertTrue(count.includes("employee_status IN ('Active', 'New joiner')"),
                string `${name} count: ${count}`);
    }
}
