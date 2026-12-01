package examples.contract_analysis.list_runs;

import ai.docudevs.client.DocuDevsClient;
// docs:start
import ai.docudevs.client.ContractAnalysisRunListOptions;
import com.fasterxml.jackson.databind.JsonNode;
// docs:end

public class Example {
    public static void main(String[] args) throws Exception {
        DocuDevsClient client = DocuDevsClient.builder()
                .apiKey(System.getenv("API_KEY"))
                .baseUrl("https://api.docudevs.ai")
                .build();

        // docs:start
        JsonNode page = client.listContractAnalysisRuns(ContractAnalysisRunListOptions.builder()
                .knowledgeBaseId(42L)
                .status("COMPLETED")
                .clientReference("deal-17")
                .size(10)
                .build());

        System.out.println("Runs found: " + page.path("total").asLong());
        for (JsonNode run : page.path("runs")) {
            System.out.println(run.path("runId").asText() + " " + run.path("clientReference").asText("-")
                    + " " + run.path("summary").path("needsAttention").asText("n/a"));
        }
        // docs:end
    }
}
