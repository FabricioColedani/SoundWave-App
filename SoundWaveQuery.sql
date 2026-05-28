CREATE TABLE genero (
    id_genero SERIAL PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL
);

CREATE TABLE artista (
    id_artista SERIAL PRIMARY KEY,
    nombre VARCHAR(150) NOT NULL,
    biografia TEXT,
    nacionalidad VARCHAR(100),
    id_genero INT REFERENCES genero(id_genero) ON DELETE SET NULL
);

CREATE TABLE cancion (
    id_cancion SERIAL PRIMARY KEY,
    titulo VARCHAR(255) NOT NULL,
    duracion INT NOT NULL, -- Duración en segundos (ej: 180 para 3 min)
    id_artista INT REFERENCES artista(id_artista) ON DELETE CASCADE
);

CREATE TABLE playlist (
    id_playlist SERIAL PRIMARY KEY,
    nombre_usuario VARCHAR(150) NOT NULL,
    id_cancion INT REFERENCES cancion(id_cancion) ON DELETE SET NULL
);

-- Tabla intermedia para la relación Muchos a Muchos entre Canciones y Playlists
CREATE TABLE cancion_playlist (
    id_playlist INT REFERENCES playlist(id_playlist) ON DELETE CASCADE,
    id_cancion INT REFERENCES cancion(id_cancion) ON DELETE CASCADE,
    PRIMARY KEY (id_playlist, id_cancion)
);

-- Insertar Géneros
INSERT INTO genero (nombre) VALUES 
('Rock'), ('Pop'), ('Reggae'), ('Trap'), ('Electronic');

-- Insertar Artistas (Asociados a sus géneros)
INSERT INTO artista (nombre, biografia, nacionalidad, id_genero) VALUES
('The Soundsmiths', 'Banda de rock alternativo formada en 2015.', 'Argentina', 1),
('Luna Eclipse', 'Cantante de pop sintético y compositora.', 'México', 2),
('Roots & Culture', 'Referentes del reggae Roots latinoamericano.', 'Jamaica', 3),
('DJ Phantom', 'Productor pionero de la música electrónica underground.', 'España', 5),
('Young Wave', 'Artista urbano rompiendo récords en plataformas.', 'Colombia', 4);

-- Carga masiva de canciones para simular el catálogo de SoundWave (> 1000 canciones)
-- Usamos un bucle anidado en PL/pgSQL para generar 1100 canciones automáticamente
DO $$
DECLARE 
    i INT := 1;
    artista_id INT;
    titulo_cancion VARCHAR;
    duracion_segundos INT;
BEGIN
    WHILE i <= 1100 LOOP
        -- Rotar entre los 5 artistas que insertamos antes
        artista_id := (i % 5) + 1; 
        titulo_cancion := 'Canción Esencial Vol. ' || i;
        -- Duraciones aleatorias entre 2 y 5 minutos (120 a 300 segundos)
        duracion_segundos := floor(random() * (300 - 120 + 1) + 120); 
        
        INSERT INTO cancion (titulo, duracion, id_artista) 
        VALUES (titulo_cancion, duracion_segundos, artista_id);
        
        i := i + 1;
    END LOOP;
END $$;

-- Insertar un par de Playlists de ejemplo
INSERT INTO playlist (nombre_usuario, id_cancion) VALUES 
('Carlos Gomez', 1),
('Maria Luz', 5);

-- Vincular algunas canciones a las playlists en la tabla intermedia
INSERT INTO cancion_playlist (id_playlist, id_cancion) VALUES 
(1, 1), (1, 2), (1, 3), (2, 4), (2, 5);

CREATE OR REPLACE FUNCTION obtener_catalogo_completo()
RETURNS TABLE(
    id_cancion INT,
    titulo VARCHAR,
    duracion_segundos INT,
    artista VARCHAR,
    genero VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        c.id_cancion,
        c.titulo,
        c.duracion AS duracion_segundos,
        a.nombre AS artista,
        g.nombre AS genero
    FROM cancion c
    JOIN artista a ON c.id_artista = a.id_artista
    JOIN genero g ON a.id_genero = g.id_genero
    ORDER BY c.id_cancion ASC;
END;
$$ LANGUAGE plpgsql;