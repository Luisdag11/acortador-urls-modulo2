const { DynamoDBClient } = require("@aws-sdk/client-dynamodb");
const { DynamoDBDocumentClient, PutCommand } = require("@aws-sdk/lib-dynamodb");

// Inicializar el cliente de DynamoDB v3 (Nativo en el runtime de Node.js 18 o superior en AWS)
const client = new DynamoDBClient({});
const docClient = DynamoDBDocumentClient.from(client);

const TABLE_NAME = process.env.DYNAMODB_TABLE || "ShortUrlsTable";


function generateShortCode() {
    const chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
    let result = "";
    for (let i = 0; i < 6; i++) {
        result += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return result;
}

exports.handler = async (event) => {
    console.log("Evento recibido:", JSON.stringify(event));

    try {
        // Validar que el cuerpo de la petición exista
        if (!event.body) {
            return {
                statusCode: 400,
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ error: "El cuerpo de la petición está vacío o no es un JSON válido." })
            };
        }

        const body = typeof event.body === "string" ? JSON.parse(event.body) : event.body;
        const { long_url } = body;

        if (!long_url) {
            return {
                statusCode: 400,
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ error: "El parámetro 'long_url' es requerido." })
            };
        }

        const shortCode = generateShortCode();
        const createdAt = new Date().toISOString().split('T')[0]; 

        const item = {
            id: shortCode,
            long_url: long_url,
            created_at: createdAt,
            clicks: 0,
            analytics: {} 
        };

        
        await docClient.send(new PutCommand({
            TableName: TABLE_NAME,
            Item: item
        }));

       
        return {
            statusCode: 201,
            headers: {
                "Content-Type": "application/json",
                "Access-Control-Allow-Origin": "*" 
            },
            body: JSON.stringify({
                short_code: shortCode,
                long_url: long_url,
                short_url: `https://miweb.com/${shortCode}` 
            })
        };

    } catch (error) {
        console.error("Error procesando la solicitud:", error);
        return {
            statusCode: 500,
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ error: "Error interno del servidor al procesar el acortamiento." })
        };
    }
};