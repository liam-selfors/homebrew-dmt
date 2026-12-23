# Homebrew formula for dmt, installed with
#
#   brew install liam-selfors/dmt/dmt
#
# It installs the downloaded biform-dmt sdist, whose checksum is pinned
# below, its pinned dependencies and the PostgreSQL driver from PyPI into a
# private virtual environment. .github/workflows/follow-pypi.yml moves `url`
# and `sha256` to each new PyPI release.
class Dmt < Formula
  desc "Data model as code: compile, plan and deploy warehouse schemas"
  homepage "https://github.com/liam-selfors/dmt"
  url "https://files.pythonhosted.org/packages/e5/2c/a66acb3983b82056cdeecc9651baacb4f104cd80b1b12ce7bfecd9dc2bdc/biform_dmt-0.1.0a13.tar.gz"
  sha256 "8db67c06e8aea28c4e8543e9e98852983ed0c320c7279d8a54ed6f68de442eaf"
  license "Apache-2.0"

  depends_on "libpq"
  depends_on "python@3.14"

  def install
    python = formula_opt_bin("python@3.14")/"python3.14"
    system python, "-m", "venv", libexec
    # The PostgreSQL driver is the `postgres` extra since 0.1.0a3. Earlier
    # releases always install it, and pip only warns about the unknown extra.
    system libexec/"bin/pip", "install", "--no-cache-dir", "#{buildpath}[postgres]"
    # psycopg[binary] bundles dylibs with too little header room for Homebrew
    # to relocate them, so drop the binary build. psycopg's pure-Python build
    # then finds Homebrew's libpq through pg_config, which the wrapper puts
    # on PATH.
    system libexec/"bin/pip", "uninstall", "--yes", "psycopg-binary"
    (bin/"dmt").write_env_script libexec/"bin/dmt",
                                 PATH: "#{Formula["libpq"].opt_bin}:$PATH"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/dmt --version")
    system bin/"dmt", "init", "shop"
    cd "shop" do
      system bin/"dmt", "compile"
      assert_match "Apply complete", shell_output("#{bin}/dmt apply")
      assert_match "1 passed, 0 failed", shell_output("#{bin}/dmt test")
    end
    ENV.prepend_path "PATH", Formula["libpq"].opt_bin
    assert_equal "python", shell_output("#{libexec}/bin/python -c 'import psycopg; print(psycopg.pq.__impl__)'").strip
  end
end
