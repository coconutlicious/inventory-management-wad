using System;
using System.Security.Cryptography;

namespace inventory_department
{
    // Passwords are saved as "salt:hash", so nobody can read them from the database
    public static class PasswordHelper
    {
        private const int Rounds = 100000;

        // Use this to make the PasswordHash value for a new administrator
        public static string Hash(string password)
        {
            byte[] salt = new byte[16];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create()) rng.GetBytes(salt);
            return Convert.ToBase64String(salt) + ":" + Convert.ToBase64String(Derive(password, salt));
        }

        public static bool Verify(string password, string saved)
        {
            string[] parts = saved.Split(':');
            if (parts.Length != 2) return false;
            byte[] expected = Convert.FromBase64String(parts[1]);
            byte[] actual = Derive(password, Convert.FromBase64String(parts[0]));

            // Compare every byte, so the time taken gives no clue about the password
            int difference = expected.Length ^ actual.Length;
            for (int i = 0; i < expected.Length && i < actual.Length; i++) difference |= expected[i] ^ actual[i];
            return difference == 0;
        }

        private static byte[] Derive(string password, byte[] salt)
        {
            using (Rfc2898DeriveBytes pbkdf2 = new Rfc2898DeriveBytes(password, salt, Rounds, HashAlgorithmName.SHA256))
                return pbkdf2.GetBytes(32);
        }
    }
}using System;
using System.Security.Cryptography;

namespace inventory_department
{
    // Passwords are saved as "salt:hash", so nobody can read them from the database
    public static class PasswordHelper
    {
        private const int Rounds = 100000;

        // Use this to make the PasswordHash value for a new administrator
        public static string Hash(string password)
        {
            byte[] salt = new byte[16];
            using (RandomNumberGenerator rng = RandomNumberGenerator.Create()) rng.GetBytes(salt);
            return Convert.ToBase64String(salt) + ":" + Convert.ToBase64String(Derive(password, salt));
        }

        public static bool Verify(string password, string saved)
        {
            string[] parts = saved.Split(':');
            if (parts.Length != 2) return false;
            byte[] expected = Convert.FromBase64String(parts[1]);
            byte[] actual = Derive(password, Convert.FromBase64String(parts[0]));

            // Compare every byte, so the time taken gives no clue about the password
            int difference = expected.Length ^ actual.Length;
            for (int i = 0; i < expected.Length && i < actual.Length; i++) difference |= expected[i] ^ actual[i];
            return difference == 0;
        }

        private static byte[] Derive(string password, byte[] salt)
        {
            using (Rfc2898DeriveBytes pbkdf2 = new Rfc2898DeriveBytes(password, salt, Rounds, HashAlgorithmName.SHA256))
                return pbkdf2.GetBytes(32);
        }
    }
}