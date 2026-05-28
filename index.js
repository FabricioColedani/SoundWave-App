// Importamos el cliente de Redis
const { createClient } = require('redis');

// Creamos y conectamos el cliente de Redis
const redisClient = createClient({
    url: 'redis://127.0.0.1:6379'
});

// Escuchamos errores y confirmamos la conexión exitosa
redisClient.on('error', (err) => console.log('Error en Redis Client', err));
redisClient.connect().then(() => console.log('Conectado exitosamente a Redis'));


const express = require('express');
const { Pool } = require('pg');
const cors = require('cors');

const app = express();
app.use(cors());
app.use(express.json());

const pool = new Pool({
    user: 'postgres',         // Tu usuario de Postgres
    host: 'localhost',        // O 127.0.0.1
    database: 'soundwave_db',    // El nombre de tu base de datos
    password: '47987217', // <--- ¡AQUÍ ESTÁ EL PROBLEMA!
    port: 5432,
});

app.get('/api/catalogo', async (req, res) => {
    try {
        // 1. Capturamos qué página pide el frontend (por defecto la pág 1, de a 20 items)
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 20;
        
        // Calculamos desde dónde empezar a traer datos en la DB (Offset)
        const offset = (page - 1) * limit;

        // 2. Creamos una Clave Única para esta página en Redis.
        // Ej para la pág 1: "catalogo:page:1:limit:20"
        const cacheKey = `catalogo:page:${page}:limit:${limit}`;

        // 3. INTENTO DE LECTURA (Caché): Le preguntamos a Redis si ya tiene esta página guardada
        const cachedData = await redisClient.get(cacheKey);

        if (cachedData) {
            // Si los datos estaban en la RAM (Cache Hit)
            console.log(`🟢 Sirviendo página ${page} desde Redis`);
            return res.json(JSON.parse(cachedData)); 
        }

        // 4. Si Redis no los tenía (Cache Miss), vamos a buscarlo a PostgreSQL (Disco)
        console.log(`🔵 Sirviendo página ${page} desde PostgreSQL (Disco)`);
        const result = await pool.query(
            'SELECT * FROM obtener_catalogo_completo() LIMIT $1 OFFSET $2', 
            [limit, offset]
        );

        // 5. ESCRITURA EN CACHÉ: Guardamos el resultado en Redis para la próxima vez.
        // setEx guarda la clave en formato String y le pone un TTL (tiempo de vida) de 60 segundos.
        await redisClient.setEx(cacheKey, 60, JSON.stringify(result.rows));

        // 6. Finalmente, devolvemos las 20 canciones al usuario
        res.json(result.rows);

    } catch (err) {
        console.error("Error en la ruta del catálogo:", err);
        res.status(500).json({ error: 'Error interno en el servidor' });
    }
});

app.listen(3000, () => console.log('Backend corriendo en http://localhost:3000'));