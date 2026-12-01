package examples.contract_analysis.decline_test_case_proposal;

import ai.docudevs.client.DocuDevsClient;
// docs:start
import com.fasterxml.jackson.databind.JsonNode;
// docs:end

public class Example {
    public static void main(String[] args) throws Exception {
        DocuDevsClient client = DocuDevsClient.builder()
                .apiKey(System.getenv("API_KEY"))
                .baseUrl("https://api.docudevs.ai")
                .build();

        // docs:start
        long caseId = 42L; // id of the case that holds the playbook documents
        String proposalId = "<proposal-id>"; // proposalId from the list of proposals

        JsonNode declined = client.declineContractAnalysisTestCaseProposal(
                caseId, proposalId, "The notice period is a commercial choice, not a playbook rule.");
        System.out.println(declined.path("status").asText());
        // docs:end
    }
}
