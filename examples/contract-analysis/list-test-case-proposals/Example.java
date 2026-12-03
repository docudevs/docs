package examples.contract_analysis.list_test_case_proposals;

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

        JsonNode proposals = client.listContractAnalysisTestCaseProposals(caseId, "open");
        for (JsonNode proposal : proposals) {
            System.out.println(proposal.path("proposalId").asText() + " " + proposal.path("contractName").asText()
                    + " " + proposal.path("clauseName").asText() + " " + proposal.path("expectedVerdict").asText());
        }
        // docs:end
    }
}
