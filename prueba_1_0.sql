-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 07-11-2025 a las 20:54:47
-- Versión del servidor: 10.4.32-MariaDB-log
-- Versión de PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `prueba_1.0`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `aeronave`
--

CREATE TABLE `aeronave` (
  `icao24` varchar(6) NOT NULL,
  `callsign` varchar(10) DEFAULT NULL,
  `aerolinea` varchar(50) NOT NULL,
  `pais_origen` varchar(50) NOT NULL,
  `ultima_sincro` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `rastreotiemporeal`
--

CREATE TABLE `rastreotiemporeal` (
  `rastreo_id` bigint(20) UNSIGNED NOT NULL,
  `icao24` varchar(6) NOT NULL,
  `epoch_reportado` int(11) NOT NULL,
  `longitud` decimal(9,6) NOT NULL,
  `latitud` decimal(9,6) NOT NULL,
  `altitud_metros` decimal(10,2) DEFAULT NULL,
  `velocidad_mps` decimal(10,2) DEFAULT NULL,
  `track` decimal(5,2) DEFAULT NULL,
  `vertical_rate` decimal(10,2) DEFAULT NULL,
  `squawk` varchar(4) DEFAULT NULL,
  `en_tierra` tinyint(1) NOT NULL,
  `estado_txt` varchar(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `aeronave`
--
ALTER TABLE `aeronave`
  ADD PRIMARY KEY (`icao24`),
  ADD KEY `idx_aeronave_callsign` (`callsign`);

--
-- Indices de la tabla `rastreotiemporeal`
--
ALTER TABLE `rastreotiemporeal`
  ADD PRIMARY KEY (`rastreo_id`),
  ADD KEY `fk_aeronave` (`icao24`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `rastreotiemporeal`
--
ALTER TABLE `rastreotiemporeal`
  MODIFY `rastreo_id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `rastreotiemporeal`
--
ALTER TABLE `rastreotiemporeal`
  ADD CONSTRAINT `fk_aeronave` FOREIGN KEY (`icao24`) REFERENCES `aeronave` (`icao24`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
