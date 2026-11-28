using System;
using System.Collections.Generic;

namespace MagicLibrary.Domain.Entities
{
    [Serializable]
    public sealed class GameState
    {
        public int SchemaVersion = 1;
        public string PlayerId = "local-player";
        public string Mana = "0";
        public long LastSettledUtcTicks;
        public List<ArchiveState> Archives = new List<ArchiveState>();
    }

    [Serializable]
    public sealed class ArchiveState
    {
        public string Id;
        public List<BookshelfState> Bookshelves = new List<BookshelfState>();
    }

    [Serializable]
    public sealed class BookshelfState
    {
        public string Id;
        public string ArchiveId;
        public List<string> EquippedSpellbookIds = new List<string>();
    }

    [Serializable]
    public sealed class SpellbookState
    {
        public string Id;
        public string DefinitionId;
    }
}
