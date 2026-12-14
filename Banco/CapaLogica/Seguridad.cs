using System;
using System.Security.Cryptography;

namespace Banco.CapaLogica
{
    /// <summary>
    /// Hash de contraseñas con PBKDF2 (SHA-256 + sal aleatoria).
    /// Formato guardado en Usuario.clave: PBKDF2$iteraciones$sal$hash (Base64).
    /// </summary>
    public static class Seguridad
    {
        private const string Prefijo = "PBKDF2";
        private const int Iteraciones = 100000;
        private const int BytesSal = 16;
        private const int BytesHash = 32;

        public static string HashearClave(string clave)
        {
            byte[] sal = new byte[BytesSal];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(sal);
            }

            byte[] hash = Derivar(clave, sal, Iteraciones);
            return string.Join("$", Prefijo, Iteraciones,
                Convert.ToBase64String(sal), Convert.ToBase64String(hash));
        }

        /// <summary>True si la clave guardada todavía está en texto plano (usuarios viejos).</summary>
        public static bool EsTextoPlano(string guardada)
        {
            return guardada == null || !guardada.StartsWith(Prefijo + "$", StringComparison.Ordinal);
        }

        public static bool VerificarClave(string clave, string guardada)
        {
            if (string.IsNullOrEmpty(clave) || string.IsNullOrEmpty(guardada)) return false;

            // Usuarios creados antes del hash: se comparan una vez y luego se migran.
            if (EsTextoPlano(guardada))
            {
                return IgualesTiempoConstante(
                    System.Text.Encoding.UTF8.GetBytes(clave),
                    System.Text.Encoding.UTF8.GetBytes(guardada));
            }

            string[] partes = guardada.Split('$');
            if (partes.Length != 4) return false;

            int iteraciones;
            if (!int.TryParse(partes[1], out iteraciones) || iteraciones <= 0) return false;

            try
            {
                byte[] sal = Convert.FromBase64String(partes[2]);
                byte[] esperado = Convert.FromBase64String(partes[3]);
                byte[] calculado = Derivar(clave, sal, iteraciones, esperado.Length);
                return IgualesTiempoConstante(calculado, esperado);
            }
            catch (FormatException)
            {
                return false;
            }
        }

        private static byte[] Derivar(string clave, byte[] sal, int iteraciones, int largo = BytesHash)
        {
            using (var pbkdf2 = new Rfc2898DeriveBytes(clave, sal, iteraciones, HashAlgorithmName.SHA256))
            {
                return pbkdf2.GetBytes(largo);
            }
        }

        private static bool IgualesTiempoConstante(byte[] a, byte[] b)
        {
            int diferencia = a.Length ^ b.Length;
            for (int i = 0; i < a.Length && i < b.Length; i++)
            {
                diferencia |= a[i] ^ b[i];
            }
            return diferencia == 0;
        }
    }
}
