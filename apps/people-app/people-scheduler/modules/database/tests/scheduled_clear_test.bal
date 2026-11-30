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

// Before 1.4.3 the backend queued Office or Unit "None" as -1, which no office or unit
// has. Such a change must still clear the field on its date, not fail.
@test:Config {}
function officeOrUnitQueuedAsMinusOneIsCleared() {
    foreach string column in ["office_id", "unit_id"] {
        test:assertEquals(valueWritten(column, -1), (), string `${column}: -1 is written as NULL`);
        test:assertEquals(valueWritten(column, ()), (), string `${column}: null is written as NULL`);
        test:assertEquals(valueWritten(column, 7), 7, string `${column}: an ID is written as it is`);
    }
}

// Only Office and Unit were ever queued as -1 for "None"; any other -1 is left to fail.
@test:Config {}
function minusOneMeansNoneForOfficeAndUnitOnly() {
    foreach string column in ["company_id", "team_id", "sub_team_id", "business_unit_id", "designation_id",
            "employment_type_id", "house_id"] {
        test:assertEquals(valueWritten(column, -1), -1, column);
    }
}

# The one value a column's SET clause writes.
#
# + column - Column the change targets
# + value - Value the change holds
# + return - The value written, or a description when there isn't exactly one plain value
function valueWritten(string column, json value) returns anydata {
    sql:ParameterizedQuery? assignment = assignmentFor(column, value);
    if assignment is () {
        return "not schedulable";
    }
    if assignment.insertions.length() != 1 {
        return "not one value";
    }
    sql:Value written = assignment.insertions[0];
    return written is anydata ? written : "not plain data";
}
