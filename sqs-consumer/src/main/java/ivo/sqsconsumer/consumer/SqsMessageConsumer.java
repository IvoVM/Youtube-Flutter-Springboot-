package ivo.sqsconsumer.consumer;

import ivo.sqsconsumer.config.SqsProperties;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.model.DeleteMessageRequest;
import software.amazon.awssdk.services.sqs.model.Message;
import software.amazon.awssdk.services.sqs.model.ReceiveMessageRequest;

@Component
public class SqsMessageConsumer {

    private static final Logger log = LoggerFactory.getLogger(SqsMessageConsumer.class);

    private final SqsClient sqsClient;
    private final SqsProperties properties;

    public SqsMessageConsumer(SqsClient sqsClient, SqsProperties properties) {
        this.sqsClient = sqsClient;
        this.properties = properties;
    }

    @Scheduled(fixedDelayString = "${app.sqs.poll-interval-ms}")
    public void poll() {
        var request = ReceiveMessageRequest.builder()
                .queueUrl(properties.queueUrl())
                .maxNumberOfMessages(properties.maxMessages())
                .waitTimeSeconds(properties.waitTimeSeconds())
                .visibilityTimeout(properties.visibilityTimeout())
                .messageAttributeNames("All")
                .build();

        var response = sqsClient.receiveMessage(request);
        if (response.messages().isEmpty()) {
            return;
        }

        for (Message message : response.messages()) {
            handleMessage(message);
        }
    }

    private void handleMessage(Message message) {
        try {
            process(message);
            sqsClient.deleteMessage(DeleteMessageRequest.builder()
                    .queueUrl(properties.queueUrl())
                    .receiptHandle(message.receiptHandle())
                    .build());
            log.info("Mensaje {} procesado y eliminado de la cola", message.messageId());
        } catch (Exception ex) {
            log.error("Error procesando mensaje {} — quedará visible de nuevo tras visibility timeout", message.messageId(), ex);
        }
    }

    /**
     * Punto de extensión: parsear el body, publicar eventos, llamar a otro servicio, etc.
     */
    protected void process(Message message) {
        log.info(
                "Mensaje recibido id={} body={} attributes={}",
                message.messageId(),
                message.body(),
                message.messageAttributes());
    }
}
