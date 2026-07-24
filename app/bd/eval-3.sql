/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.14-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: instituto
-- ------------------------------------------------------
-- Server version	10.11.14-MariaDB-0+deb12u2

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `alumnos`
--

DROP TABLE IF EXISTS `alumnos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `alumnos` (
  `numero_expediente_alumnos` varchar(100) NOT NULL,
  `nombre_alumnos` varchar(100) DEFAULT NULL,
  `apellidos_alumnos` varchar(150) DEFAULT NULL,
  `fecha_nacimiento_alumnos` date DEFAULT NULL,
  `id_cursos` int(11) DEFAULT NULL,
  PRIMARY KEY (`numero_expediente_alumnos`),
  KEY `id_cursos` (`id_cursos`),
  CONSTRAINT `alumnos_ibfk_1` FOREIGN KEY (`id_cursos`) REFERENCES `cursos` (`id_cursos`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `alumnos`
--

LOCK TABLES `alumnos` WRITE;
/*!40000 ALTER TABLE `alumnos` DISABLE KEYS */;
INSERT INTO `alumnos` VALUES
('EXP-001','Valeria','Monagas Moreno','2001-09-20',101),
('EXP-002','Jhoel','Sanchez Araque','2007-05-26',101),
('EXP-003','Yeicxibeth','De La Rosa Fernandez','2007-11-23',101),
('EXP-004','Mariangel','Tovar Moreno','2010-03-13',102),
('EXP-005','Daniela','Medina Torres','2005-04-23',102),
('EXP-006','Joselin','Pereira Guerrero','2006-12-27',102),
('EXP-007','Jose','Martinez Ocasio','2002-08-19',103),
('EXP-008','Angel','Varela Quevedo','2002-11-25',103),
('EXP-009','Kerly','Apodaca Morales','2002-01-04',104),
('EXP-010','Lucciano','Alvarez Camargo','2008-08-20',104);
/*!40000 ALTER TABLE `alumnos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cursos`
--

DROP TABLE IF EXISTS `cursos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `cursos` (
  `id_cursos` int(11) NOT NULL,
  `numero_expediente_delegado_cursos` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id_cursos`),
  UNIQUE KEY `uq_delegado_unico` (`numero_expediente_delegado_cursos`),
  CONSTRAINT `fk_curso_delegado` FOREIGN KEY (`numero_expediente_delegado_cursos`) REFERENCES `alumnos` (`numero_expediente_alumnos`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cursos`
--

LOCK TABLES `cursos` WRITE;
/*!40000 ALTER TABLE `cursos` DISABLE KEYS */;
INSERT INTO `cursos` VALUES
(105,NULL),
(106,NULL),
(107,NULL),
(108,NULL),
(109,NULL),
(110,NULL),
(101,'EXP-001'),
(102,'EXP-004'),
(103,'EXP-008'),
(104,'EXP-010');
/*!40000 ALTER TABLE `cursos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `materias`
--

DROP TABLE IF EXISTS `materias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `materias` (
  `codigo_materias` varchar(20) NOT NULL,
  `nombre_materias` varchar(100) DEFAULT NULL,
  `ci_profesores` int(11) DEFAULT NULL,
  PRIMARY KEY (`codigo_materias`),
  KEY `fk_materias_profesores` (`ci_profesores`),
  CONSTRAINT `fk_materias_profesores` FOREIGN KEY (`ci_profesores`) REFERENCES `profesores` (`ci_profesores`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `materias`
--

LOCK TABLES `materias` WRITE;
/*!40000 ALTER TABLE `materias` DISABLE KEYS */;
INSERT INTO `materias` VALUES
('ADMI-EMP','Administracio de Empresas',30303),
('ALGB','Algebra',50505),
('AMB-DES','Ambiente y Desarrollo',70707),
('CIR-ELEC','Circuito Electricos',10101),
('DIB I','Dibujo I',40404),
('DISÑ','Diseño',60606),
('FIS-I','Fisica I',20202),
('FIS-II','Fisica II',20202),
('HIS-I','Historia I',101010),
('LENG-I','Historia I',90909),
('LENG-PROG','Lengauje de Programacion',80808),
('MAT-I','Matematica I',50505),
('MAT-II','Matematica II',50505),
('TEOR-CNTL','Teoria de Control',20202);
/*!40000 ALTER TABLE `materias` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `matriculas`
--

DROP TABLE IF EXISTS `matriculas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `matriculas` (
  `id_matriculas` varchar(100) NOT NULL,
  `numero_expediente_alumnos` varchar(100) DEFAULT NULL,
  `codigo_materias` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`id_matriculas`),
  KEY `numero_expediente_alumnos` (`numero_expediente_alumnos`),
  KEY `codigo_materias` (`codigo_materias`),
  CONSTRAINT `matriculas_ibfk_1` FOREIGN KEY (`numero_expediente_alumnos`) REFERENCES `alumnos` (`numero_expediente_alumnos`) ON UPDATE CASCADE,
  CONSTRAINT `matriculas_ibfk_2` FOREIGN KEY (`codigo_materias`) REFERENCES `materias` (`codigo_materias`) ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `matriculas`
--

LOCK TABLES `matriculas` WRITE;
/*!40000 ALTER TABLE `matriculas` DISABLE KEYS */;
INSERT INTO `matriculas` VALUES
('REM-001','EXP-001','ADMI-EMP'),
('REM-0010','EXP-010','MAT-II'),
('REM-002','EXP-002','LENG-I'),
('REM-003','EXP-003','DISÑ'),
('REM-004','EXP-004','DIB I'),
('REM-005','EXP-005','FIS-I'),
('REM-006','EXP-006','FIS-II'),
('REM-007','EXP-007','ALGB'),
('REM-008','EXP-008','CIR-ELEC'),
('REM-009','EXP-009','CIR-ELEC');
/*!40000 ALTER TABLE `matriculas` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `profesores`
--

DROP TABLE IF EXISTS `profesores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `profesores` (
  `ci_profesores` int(11) NOT NULL,
  `nombre_profesores` varchar(100) DEFAULT NULL,
  `direccion_profesores` text DEFAULT NULL,
  `telefono_profesores` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`ci_profesores`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `profesores`
--

LOCK TABLES `profesores` WRITE;
/*!40000 ALTER TABLE `profesores` DISABLE KEYS */;
INSERT INTO `profesores` VALUES
(10101,'Elva Moncada','Los Cortijos','04128794573'),
(20202,'Victor Gutierrez','La Pastora','04241597841'),
(30303,'Carlos Palma','Santa Rosalia','04148796523'),
(40404,'Casimiro Barjas','La Panteon','04127894561'),
(50505,'Luz Mindiola','Miraflores','04227896321'),
(60606,'German Gonzalez','La Campiña','04145623691'),
(70707,'Luis Da Costa','El Recreo','04123215687'),
(80808,'Carlos Romero','Plaza Venezuela','0412874364'),
(90909,'Horacio Yanez','La California','04125462110'),
(101010,'Oscar Lozano','Los Dos Caminos','04245327459');
/*!40000 ALTER TABLE `profesores` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-07-08 23:15:56
