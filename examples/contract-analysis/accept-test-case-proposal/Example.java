package examples.contract_analysis.accept_test_case_proposal;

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

        JsonNode suite = client.getContractAnalysisTestSuite(caseId);

        JsonNode accepted = client.acceptContractAnalysisTestCaseProposal(
                caseId, proposalId, suite.path("revision").asLong());
        System.out.println(accepted.path("proposal").path("status").asText() + " "
                + accepted.path("suite").path("revision").asLong());
        // docs:end
    }
}
