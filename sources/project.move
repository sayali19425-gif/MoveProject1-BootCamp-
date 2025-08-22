module MyModule::crowdfunding {
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    /// Crowdfunding project stored under the project owner's account
    struct Project has key {
        total_funds: u64,
        goal: u64,
    }

    /// Create a project under `owner` with a target `goal` (in octas).
    public entry fun create_project(owner: &signer, goal: u64) {
        // Will abort if a Project already exists under this account.
        move_to(owner, Project { total_funds: 0, goal })
    }

    /// Contribute `amount` of APT (octas) to the project at `project_owner`.
    public entry fun contribute_to_project(
        contributor: &signer,
        project_owner: address,
        amount: u64
    ) acquires Project {
        // Will abort if no Project exists under `project_owner`.
        let project = borrow_global_mut<Project>(project_owner);
        // Handles withdraw+deposit internally.
        coin::transfer<AptosCoin>(contributor, project_owner, amount);
        project.total_funds = project.total_funds + amount;
    }

    /// Read the (total_funds, goal) for the project at `owner`.
    public fun get_totals(owner: address): (u64, u64) acquires Project {
        let p = borrow_global<Project>(owner);
        (p.total_funds, p.goal)
    }

    /// Utility: check if a project exists at `owner`.
    public fun has_project(owner: address): bool {
        exists<Project>(owner)
    }
}
