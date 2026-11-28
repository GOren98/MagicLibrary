using System.Collections;
using NUnit.Framework;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.TestTools;

namespace MagicLibrary.Tests
{
    public class SmokeTests
    {
        [UnityTest]
        public IEnumerator BootstrapScene_ContainsCanvas()
        {
            SceneManager.LoadScene("Bootstrap");
            yield return null;
            Assert.IsNotNull(GameObject.Find("Main Canvas"));
            Assert.IsNotNull(GameObject.Find("EventSystem"));
        }
    }
}
