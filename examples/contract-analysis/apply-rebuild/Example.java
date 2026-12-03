package examples.contract_analysis.apply_rebuild;

import ai.docudevs.client.DocuDevsClient;
// docs:start
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
// docs:end

public class Example {
    public static void main(String[] args) throws Exception {
        DocuDevsClient client = DocuDevsClient.builder()
                .apiKey(System.getenv("API_KEY"))
                .baseUrl("https://api.docudevs.ai")
                .build();

        // docs:start
        long caseId = 42L; // id of the case that holds the playbook
        String rebuildJob = "<rebuild-job>"; // pendingRebuild.generationJobGuid from the profile

        JsonNode comparison = client.getContractAnalysisGenerationComparison(caseId, rebuildJob);
        for (JsonNode element : comparison.path("elements")) {
            System.out.println(element.path("clauseId").asText() + ": " + element.path("kind").asText()
                    + ", default " + element.path("defaultAction").asText());
        }

        // Keep the current version of one clause; every other listed clause takes its default
        JsonNode decisions = new ObjectMapper().readTree("{\"liability_cap\": {\"action\": \"keep_current\"}}");
        JsonNode applied = client.applyContractAnalysisGeneration(caseId, rebuildJob,
                comparison.path("currentDraftRevision").asLong(),
                comparison.path("currentDraftFingerprint").asText(),
                decisions);
        System.out.println("Draft revision " + applied.path("draftRevision").asLong()
                + ", changed: " + applied.path("changed").asBoolean());
        // docs:end
    }
}
