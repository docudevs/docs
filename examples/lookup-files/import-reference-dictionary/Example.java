package examples.lookup_files.import_reference_dictionary;

import ai.docudevs.client.DocuDevsClient;

// docs:start
import ai.docudevs.client.UploadRequest;
import com.fasterxml.jackson.databind.JsonNode;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HexFormat;
// docs:end

public class Example {
    public static void main(String[] args) throws Exception {
        DocuDevsClient client = DocuDevsClient.builder()
                .apiKey(System.getenv("API_KEY"))
                .baseUrl("https://api.docudevs.ai")
                .build();

        // docs:start
        byte[] original = Files.readAllBytes(Path.of("reference-codes.csv"));
        String expectedHash = HexFormat.of().formatHex(
                MessageDigest.getInstance("SHA-256").digest(original));
        client.uploadConfigurationLookupFile("invoice-config",
                new UploadRequest("reference-codes.csv", "text/csv", original),
                "reference-jsonl");

        JsonNode metadata = client.getConfiguration("invoice-config").path("lookupFile");
        if (!"reference-jsonl".equals(metadata.path("runtimeArtifactType").asText())
                || !expectedHash.equals(metadata.path("sha256").asText())) {
            throw new IllegalStateException("Dictionary metadata does not match the uploaded file");
        }
        byte[] downloaded = client.downloadConfigurationLookupFile("invoice-config");
        String actualHash = HexFormat.of().formatHex(
                MessageDigest.getInstance("SHA-256").digest(downloaded));
        if (!expectedHash.equals(actualHash)) {
            throw new IllegalStateException("Downloaded dictionary does not match the uploaded file");
        }
        Files.write(Path.of("reference-codes-downloaded.csv"), downloaded);
        System.out.println("Dictionary SHA-256: " + actualHash);
        client.deleteConfigurationLookupFile("invoice-config");
        // docs:end
    }
}
