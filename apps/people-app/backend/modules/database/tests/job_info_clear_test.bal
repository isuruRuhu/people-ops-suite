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

import ballerina/constraint;
import ballerina/test;

# Whether a job-info update with this agreement end date passes its constraints.
#
# + agreementEndDate - Agreement end date to check
# + return - true when the payload is accepted
isolated function agreementEndDateAccepted(string agreementEndDate) returns boolean {
    UpdateEmployeeJobInfoPayload|error result = constraint:validate({agreementEndDate});
    return result is UpdateEmployeeJobInfoPayload;
}

@test:Config {}
isolated function testAnEmptyAgreementEndDateIsAccepted() {
    // An empty string is how a client asks for the date to be cleared, as for the probation end date.
    test:assertTrue(agreementEndDateAccepted(""));
    test:assertTrue(agreementEndDateAccepted("2027-03-31"));
}

@test:Config {}
isolated function testAnAgreementEndDateThatIsNotADateIsRefused() {
    test:assertFalse(agreementEndDateAccepted("31/03/2027"));
    test:assertFalse(agreementEndDateAccepted(" "));
}

@test:Config {}
isolated function testAnEmptyAgreementEndDateClearsTheColumn() {
    string sql = sqlText(updateEmployeeJobInfoQuery("LK100001", {agreementEndDate: ""}, "admin@wso2.com"));
    test:assertTrue(sql.includes("agreement_end_date = NULL"), sql);
}

@test:Config {}
isolated function testScheduledClearsAreTheValuesThatClearAppliedNow() {
    test:assertTrue(isScheduledClear("agreementEndDate", ""));
    test:assertTrue(isScheduledClear("probationEndDate", ""));
    test:assertTrue(isScheduledClear("officeId", OFFICE_CLEAR_SENTINEL));
    test:assertTrue(isScheduledClear("unitId", UNIT_CLEAR_SENTINEL));
}

@test:Config {}
isolated function testValuesThatSetAColumnAreNotScheduledClears() {
    test:assertFalse(isScheduledClear("agreementEndDate", "2027-03-31"));
    test:assertFalse(isScheduledClear("officeId", 12));
    test:assertFalse(isScheduledClear("unitId", 3));
    // -1 is only a sentinel for the office and unit; for any other field it's a value.
    test:assertFalse(isScheduledClear("teamId", -1));
    test:assertFalse(isScheduledClear("subTeamId", -1));
    // An empty string clears only the two dates; for a text field it's the value.
    test:assertFalse(isScheduledClear("jobRole", ""));
}
