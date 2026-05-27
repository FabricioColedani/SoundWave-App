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
    user: 'postgres',           
    host: 'localhost',
    database: 'soundwave_db',   
    password: 'fuCC-217',   
    port: 5432,
});

app.get('/api/catalogo', async (req, res) => {
    try {

        const result = await pool.query('SELECT * FROM obtener_catalogo()'); 
        
    
        res.json(result.rows); 
        
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'Error en el servidor' });
    }
});

app.listen(3000, () => console.log('Backend corriendo en http://localhost:3000'));