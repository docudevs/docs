package examples.contract_analysis.rebuild_from_guidelines;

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
        long caseId = 42L; // id of the case that holds the playbook and its guidelines

        // A rebuild uses the draft's sides and scope; the sides given here are ignored
        JsonNode started = client.generateContractAnalysisProfile(caseId, "Acme Corp", "Globex Ltd");
        System.out.println("Rebuild job: " + started.path("jobGuid").asText());

        long deadline = System.currentTimeMillis() + 3_000_000L;
        String state = "running";
        while (state.equals("running") && System.currentTimeMillis() < deadline) {
            Thread.sleep(15_000L);
            JsonNode profile = client.getContractAnalysisProfile(caseId, "draft");
            state = profile.path("pendingRebuild").path("state").asText("none");
            System.out.println("Rebuild: " + state);
        }
        // docs:end
    }
}
