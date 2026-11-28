using System;
using System.Collections.Generic;
using MagicLibrary.Domain.Entities;

namespace MagicLibrary.Domain.Validation
{
    public static class StateValidator
    {
        public static void Validate(GameState state)
        {
            if (state == null) throw new ArgumentNullException(nameof(state));
            if (state.SchemaVersion != 1) throw new ArgumentException("Unsupported save schema.");
            if (state.Archives == null) throw new ArgumentException("Archives cannot be null.");
            var ids = new HashSet<string>(StringComparer.Ordinal);
            foreach (var archive in state.Archives)
            {
                if (archive == null || string.IsNullOrEmpty(archive.Id) || !ids.Add(archive.Id))
                    throw new ArgumentException("Invalid or duplicate archive ID.");
                if (archive.Bookshelves == null) throw new ArgumentException("Bookshelves cannot be null.");
                foreach (var bookshelf in archive.Bookshelves)
                {
                    if (bookshelf == null || string.IsNullOrEmpty(bookshelf.Id) || !ids.Add(bookshelf.Id))
                        throw new ArgumentException("Invalid or duplicate bookshelf ID.");
                    if (bookshelf.ArchiveId != archive.Id)
                        throw new ArgumentException("Bookshelf archive reference mismatch.");
                }
            }
        }
    }
}
