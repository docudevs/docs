package examples.contract_analysis.read_check_contract;

import ai.docudevs.client.DocuDevsClient;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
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
        String runId = "<run-id>"; // runId returned when the check was created

        JsonNode contract = client.getContractAnalysisRunContract(runId);
        for (JsonNode document : contract.path("documents")) {
            System.out.println(document.path("filename").asText() + " " + document.path("role").asText()
                    + " text: " + document.path("textAvailable").asBoolean());
        }

        String mainJobGuid = contract.path("documents").get(0).path("jobGuid").asText();
        String text = client.getContractAnalysisRunContractText(runId, mainJobGuid);
        Files.writeString(Path.of("contract.txt"), text, StandardCharsets.UTF_8);
        // docs:end
    }
}
