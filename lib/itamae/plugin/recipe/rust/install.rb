# c.f. https://www.rust-lang.org/learn/get-started

[
  "curl"
].each do |name|
  package name
end

rust_env = "CARGO_HOME=#{node[:rust][:cargo_home]}"
rustc  = "#{rust_env} #{node[:rust][:cargo_home]}/bin/rustc"
rustup = "#{rust_env} #{node[:rust][:cargo_home]}/bin/rustup"

execute "curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | #{rust_env} sh -s -- -y" do
  not_if "#{rustc} --version"

  if node[:rust][:user]
    user node[:rust][:user]
  end
end

if node[:rust][:version]
  version = node[:rust][:version]
  # Never self-update during a deploy: it turns a no-op toolchain check into a
  # network download that can fail the whole run.
  rustup_install = "#{rustup} install --no-self-update #{version}"

  if node[:rust][:rustup_install_option]
    rustup_install << " #{node[:rust][:rustup_install_option]}"
  end

  execute rustup_install do
    # `rustc --version` prints the compiler version (e.g. "1.100.1") and never
    # the channel name, so grepping it for "stable" always failed and made this
    # run on every deploy. Ask rustup which toolchains are installed instead.
    not_if "#{rustup} toolchain list | grep -q '^#{version}'"

    if node[:rust][:user]
      user node[:rust][:user]
    end
  end

  execute "#{rustup} default #{version}" do
    not_if "#{rustup} default | grep -q '^#{version}'"

    if node[:rust][:user]
      user node[:rust][:user]
    end
  end
end
