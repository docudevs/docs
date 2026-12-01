package examples.contract_analysis.list_unchecked_contracts;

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
        JsonNode unchecked = client.listUncheckedContracts(42L);

        for (JsonNode contract : unchecked.path("contracts")) {
            System.out.println(contract.path("documentId").asText() + " " + contract.path("filename").asText()
                    + " " + contract.path("processingStatus").asText());
        }
        // docs:end
    }
}
