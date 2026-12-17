
class BarraBusqueda {
  // Normaliza el texto para ignorar mayúsculas y tildes.
  static String normalizar(String texto) {
    return texto
        .toLowerCase()
        .trim()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
  }

  // Comprueba si alguno de los campos contiene lo buscado.
  static bool coincide(String busqueda, List<String?> campos) {
    final consulta = normalizar(busqueda);

    if (consulta.isEmpty) return true;

    return campos.any((campo) {
      if (campo == null || campo.trim().isEmpty) return false;

      return normalizar(campo).contains(consulta);
    });
  }
}
