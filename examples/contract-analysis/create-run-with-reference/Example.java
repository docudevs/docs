package examples.contract_analysis.create_run_with_reference;

import ai.docudevs.client.DocuDevsClient;
// docs:start
import ai.docudevs.client.generated.model.ContractAnalysisRunRequest;
import ai.docudevs.client.generated.model.ContractPackageMemberRequest;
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
        ContractAnalysisRunRequest request = new ContractAnalysisRunRequest()
                .anchorJobGuid("<agreement-job>")
                .knowledgeBaseId(42L)
                .mode("published")
                .idempotencyKey("request-2")
                .clientReference("deal-17")
                .metadata(Map.of("region", "nordics"))
                .profileRevision(4L)
                .statedFacts(Map.of("governingLaw", "Finland"))
                .addPackageMembersItem(new ContractPackageMemberRequest().jobGuid("<agreement-job>").role("agreement"));

        JsonNode created = client.createContractAnalysisRun(request);
        System.out.println("Run ID: " + created.path("runId").asText());
        // docs:end
    }
}
