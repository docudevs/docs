package examples.contract_analysis.propose_check_test_case;

import ai.docudevs.client.DocuDevsClient;
// docs:start
import com.fasterxml.jackson.databind.JsonNode;
import java.util.Map;
// docs:end

public class Example {
    public static void main(String[] args) throws Exception {
        DocuDevsClient client = DocuDevsClient.builder()
                .apiKey(System.getenv("API_KEY"))
                .baseUrl("https://api.docudevs.ai")
                .build();

        // docs:start
        String runId = "<run-id>"; // runId returned when the check was created
        String resultFingerprint = "<result-fingerprint>"; // resultFingerprint of that check

        JsonNode proposal = client.proposeContractAnalysisRunTestCase(
                runId,
                resultFingerprint,
                "notice",
                "flagged",
                Map.of("short-notice", "triggered"),
                "Two days of notice is too short for this supplier.",
                "notice-proposal-1");
        System.out.println(proposal.path("proposalId").asText() + " " + proposal.path("status").asText());
        // docs:end
    }
}
