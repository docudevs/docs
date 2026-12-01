package examples.contract_analysis.delete_run;

import ai.docudevs.client.DocuDevsClient;

public class Example {
    public static void main(String[] args) throws Exception {
        DocuDevsClient client = DocuDevsClient.builder()
                .apiKey(System.getenv("API_KEY"))
                .baseUrl("https://api.docudevs.ai")
                .build();

        // docs:start
        String runId = "<run-id>"; // runId returned when the run was created
        client.deleteContractAnalysisRun(runId, true);
        System.out.println("Run removed");
        // docs:end
    }
}
