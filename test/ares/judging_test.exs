defmodule Ares.JudgingTest do
  use Ares.DataCase

  alias Ares.Judging

  describe "scores" do
    alias Ares.Judging.Score

    import Ares.JudgingFixtures

    @invalid_attrs %{criteria: nil, notes: nil}

    test "list_scores/0 returns all scores" do
      score = score_fixture()
      assert Judging.list_scores() == [score]
    end

    test "get_score!/1 returns the score with given id" do
      score = score_fixture()
      assert Judging.get_score!(score.id) == score
    end

    test "create_score/1 with valid data creates a score" do
      judge = Ares.AccountsFixtures.user_fixture()
      project = Ares.ProjectsFixtures.project_fixture()

      valid_attrs = %{
        criteria: %{},
        notes: "some notes",
        judge_id: judge.id,
        project_id: project.id
      }

      assert {:ok, %Score{} = score} = Judging.create_score(valid_attrs)
      assert score.judge_id == judge.id
      assert score.project_id == project.id
      assert score.notes == "some notes"
    end

    test "create_score/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Judging.create_score(@invalid_attrs)
    end

    test "update_score/2 with valid data updates the score" do
      score = score_fixture()
      update_attrs = %{criteria: %{}, notes: "some updated notes"}

      assert {:ok, %Score{} = score} = Judging.update_score(score, update_attrs)
      assert score.criteria == %{}
      assert score.notes == "some updated notes"
    end

    test "update_score/2 with invalid data returns error changeset" do
      score = score_fixture()
      assert {:error, %Ecto.Changeset{}} = Judging.update_score(score, @invalid_attrs)
      assert score == Judging.get_score!(score.id)
    end

    test "delete_score/1 deletes the score" do
      score = score_fixture()
      assert {:ok, %Score{}} = Judging.delete_score(score)
      assert_raise Ecto.NoResultsError, fn -> Judging.get_score!(score.id) end
    end

    test "change_score/1 returns a score changeset" do
      score = score_fixture()
      assert %Ecto.Changeset{} = Judging.change_score(score)
    end

    test "upsert_score/3 creates a score when the judge hasn't scored the project yet" do
      judge = Ares.AccountsFixtures.user_fixture()
      project = Ares.ProjectsFixtures.project_fixture()

      assert {:ok, %Score{} = score} =
               Judging.upsert_score(judge.id, project.id, %{criteria: %{}, notes: "good"})

      assert score.judge_id == judge.id
      assert score.project_id == project.id
    end

    test "upsert_score/3 updates the existing score instead of creating another" do
      score = score_fixture()

      assert {:ok, updated} =
               Judging.upsert_score(score.judge_id, score.project_id, %{notes: "changed my mind"})

      assert updated.id == score.id
      assert updated.notes == "changed my mind"
      assert length(Judging.list_scores()) == 1
    end

    test "upsert_score/3 with invalid data returns error changeset" do
      judge = Ares.AccountsFixtures.user_fixture()
      project = Ares.ProjectsFixtures.project_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Judging.upsert_score(judge.id, project.id, @invalid_attrs)
    end

    test "a judge cannot have two scores for the same project" do
      score = score_fixture()

      assert {:error, changeset} =
               Judging.create_score(%{
                 criteria: %{},
                 judge_id: score.judge_id,
                 project_id: score.project_id
               })

      assert %{judge_id: ["has already been taken"]} = errors_on(changeset)
    end

    test "scores_for_judge/1 returns only that judge's scores" do
      score = score_fixture()
      _other = score_fixture()

      assert [found] = Judging.scores_for_judge(score.judge_id)
      assert found.id == score.id
    end

    test "scores_for_project/1 returns only that project's scores" do
      score = score_fixture()
      _other = score_fixture()

      assert [found] = Judging.scores_for_project(score.project_id)
      assert found.id == score.id
    end
  end
end
