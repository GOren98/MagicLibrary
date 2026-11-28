using System;
using MagicLibrary.Domain.Entities;
using MagicLibrary.Domain.Validation;
using NUnit.Framework;

namespace MagicLibrary.Tests
{
    public class StateValidatorTests
    {
        [Test]
        public void EmptyInitialState_IsValid()
        {
            Assert.DoesNotThrow(() => StateValidator.Validate(new GameState()));
        }

        [Test]
        public void DuplicateArchiveId_IsRejected()
        {
            var state = new GameState();
            state.Archives.Add(new ArchiveState { Id = "a" });
            state.Archives.Add(new ArchiveState { Id = "a" });
            Assert.Throws<ArgumentException>(() => StateValidator.Validate(state));
        }

        [Test]
        public void IncorrectBookshelfParent_IsRejected()
        {
            var state = new GameState();
            var archive = new ArchiveState { Id = "a" };
            archive.Bookshelves.Add(new BookshelfState { Id = "b", ArchiveId = "other" });
            state.Archives.Add(archive);
            Assert.Throws<ArgumentException>(() => StateValidator.Validate(state));
        }
    }
}
