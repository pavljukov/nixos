{ ... }:

{
  # Git. Имя автора задано, e-mail намеренно НЕ хранится в репозитории:
  # он настраивается локально командой `git config --global user.email ...`,
  # чтобы личные данные не попадали в публичную историю конфигурации.
  programs.git = {
    enable = true;
    settings = {
      user.name = "Ivan Pavlyukov";
      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
    };
  };

  # delta — улучшенный постраничный вывод git diff.
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
}
