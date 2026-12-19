import { createAsyncThunk, createSlice } from "@reduxjs/toolkit";
import type { ActivityItem, BalanceRow, Group, GroupInput, SettlementInput, SimplifiedTransfer } from "./types";
import {
    createGroupRequest,
    fetchGroupsRequest,
    fetchGroupByIdRequest,
    fetchGroupExpensesRequest,
    addMembersRequest,
    fetchGroupBalancesRequest,
    createSettlementRequest,
    fetchGroupActivityRequest,
} from "./groupsApi";
import axios from "axios";
import type { Expense, ExpenseInput } from "../expenses/types";
import { createExpenseRequest } from "../expenses/expenseApi";

type GroupsState = {
    groups: Group[]
    status: "idle" | "loading" | "error"
    error: string | null
    createStatus: "idle" | "loading" | "failed"
    currentGroup: Group | null
    currentExpenses: Expense[]
    expensesNextCursor: string | null
    expensesHasMore: boolean
    expensesMoreStatus: "idle" | "loading" | "failed"
    detailStatus: "idle" | "loading" | "failed"
    expenseStatus: "idle" | "loading" | "failed"
    addMemberStatus: "idle" | "loading" | "failed"
    balances: BalanceRow[]
    simplified: SimplifiedTransfer[]
    balancesStatus: "idle" | "loading" | "failed"
    settleStatus: "idle" | "loading" | "failed"
    activity: ActivityItem[]
    activityStatus: "idle" | "loading" | "failed"
}

const initialState: GroupsState = {
    groups: [],
    status: "idle",
    error: null,
    createStatus: "idle",
    currentGroup: null,
    currentExpenses: [],
    expensesNextCursor: null,
    expensesHasMore: false,
    expensesMoreStatus: "idle",
    detailStatus: "idle",
    expenseStatus: "idle",
    addMemberStatus: "idle",
    balances: [],
    simplified: [],
    balancesStatus: "idle",
    settleStatus: "idle",
    activity: [],
    activityStatus: "idle",
}

const errorMessage = (err: unknown) =>
    axios.isAxiosError(err)
        ? err.response?.data?.message ?? "Something went wrong"
        : "Something went wrong"

export const createGroup = createAsyncThunk("groups/create", async (data: GroupInput, { rejectWithValue }) => {
    try {
        return await createGroupRequest(data);
    } catch (error) {
        return rejectWithValue(errorMessage(error));
    }
});

export const fetchGroups = createAsyncThunk("groups/fetch", async (_, { rejectWithValue }) => {
    try {
        return await fetchGroupsRequest();
    } catch (error) {
        return rejectWithValue(errorMessage(error));
    }
});

export const fetchGroupDetails = createAsyncThunk(`group/details`, async (id: string, { rejectWithValue }) => {
    try {
        const [group, expenses] = await Promise.all([
            fetchGroupByIdRequest(id),
            fetchGroupExpensesRequest(id),
        ]);
        return { group, expenses };
    } catch (error) {
        return rejectWithValue(errorMessage(error));
    }
});

export const fetchMoreGroupExpenses = createAsyncThunk(
    "group/moreExpenses",
    async (groupId: string, { getState, rejectWithValue }) => {
        try {
            const { expensesNextCursor, expensesHasMore } = (getState() as { groups: GroupsState }).groups
            if (!expensesHasMore || !expensesNextCursor) {
                return { items: [] as Expense[], nextCursor: expensesNextCursor, hasMore: false }
            }
            return await fetchGroupExpensesRequest(groupId, expensesNextCursor)
        } catch (error) {
            return rejectWithValue(errorMessage(error))
        }
    },
    {
        condition: (_, { getState }) => {
            const { expensesHasMore, expensesNextCursor, expensesMoreStatus } =
                (getState() as { groups: GroupsState }).groups
            return expensesHasMore && Boolean(expensesNextCursor) && expensesMoreStatus !== "loading"
        },
    }
)

export const createExpense = createAsyncThunk(`groups/createExpense`, async (data: ExpenseInput, { rejectWithValue }) => {
    try {
        return await createExpenseRequest(data);
    } catch (error) {
        return rejectWithValue(errorMessage(error));
    }
});

export const addMembers = createAsyncThunk(
    "groups/addMembers",
    async ({ groupId, emails }: { groupId: string; emails: string[] }, { rejectWithValue }) => {
        try {
            return await addMembersRequest(groupId, emails)
        } catch (error) {
            return rejectWithValue(errorMessage(error))
        }
    }
)

export const fetchGroupBalances = createAsyncThunk(
    "groups/fetchBalances",
    async (groupId: string, { rejectWithValue }) => {
        try {
            return await fetchGroupBalancesRequest(groupId)
        } catch (error) {
            return rejectWithValue(errorMessage(error))
        }
    }
)

export const createSettlement = createAsyncThunk(
    "groups/createSettlement",
    async (data: SettlementInput, { rejectWithValue, dispatch }) => {
        try {
            const result = await createSettlementRequest(data)
            dispatch(fetchGroupBalances(data.group))
            return result
        } catch (error) {
            return rejectWithValue(errorMessage(error))
        }
    }
)

export const fetchGroupActivity = createAsyncThunk(
    "groups/fetchActivity",
    async (groupId: string, { rejectWithValue }) => {
        try {
            return await fetchGroupActivityRequest(groupId)
        } catch (error) {
            return rejectWithValue(errorMessage(error))
        }
    }
)

export const groupsSlice = createSlice({
    name: "Groups",
    initialState,
    reducers: {},
    extraReducers: (builder) => {
        builder.addCase(createGroup.pending, (state) => {
            state.createStatus = "loading";
            state.error = null;
        })
        builder.addCase(createGroup.fulfilled, (state, action) => {
            state.createStatus = "idle";
            state.groups.unshift(action.payload);
        })
        builder.addCase(createGroup.rejected, (state, action) => {
            state.createStatus = "failed";
            state.error = (action.payload as string) ?? "Failed to create group";
        })

        builder.addCase(fetchGroups.pending, (state) => {
            state.status = "loading";
            state.error = null;
        })
        builder.addCase(fetchGroups.fulfilled, (state, action) => {
            state.status = "idle";
            state.groups = action.payload;
        })
        builder.addCase(fetchGroups.rejected, (state, action) => {
            state.status = "error";
            state.error = (action.payload as string) ?? "Failed to load groups";
        });

        builder.addCase(fetchGroupDetails.pending, (state) => {
            state.detailStatus = "loading";
            state.error = null;
            state.currentGroup = null;
            state.currentExpenses = [];
            state.expensesNextCursor = null;
            state.expensesHasMore = false;
            state.expensesMoreStatus = "idle";
            state.balances = [];
            state.simplified = [];
            state.balancesStatus = "idle";
            state.activity = [];
            state.activityStatus = "idle";
        });
        builder.addCase(fetchGroupDetails.fulfilled, (state, action) => {
            state.detailStatus = "idle";
            state.error = null;
            state.currentGroup = action.payload.group;
            state.currentExpenses = action.payload.expenses.items;
            state.expensesNextCursor = action.payload.expenses.nextCursor;
            state.expensesHasMore = action.payload.expenses.hasMore;
        });
        builder.addCase(fetchMoreGroupExpenses.pending, (state) => {
            state.expensesMoreStatus = "loading"
        })
        builder.addCase(fetchMoreGroupExpenses.fulfilled, (state, action) => {
            state.expensesMoreStatus = "idle"
            state.currentExpenses.push(...action.payload.items)
            state.expensesNextCursor = action.payload.nextCursor
            state.expensesHasMore = action.payload.hasMore
        })
        builder.addCase(fetchMoreGroupExpenses.rejected, (state, action) => {
            state.expensesMoreStatus = "failed"
            state.error = (action.payload as string) ?? "Failed to load more expenses"
        })
        builder.addCase(fetchGroupDetails.rejected, (state, action) => {
            state.detailStatus = "failed";
            state.error = (action.payload as string) ?? "Failed to fetch group details";
        });

        builder.addCase(createExpense.pending, (state) => {
            state.expenseStatus = "loading";
            state.error = null;
        });
        builder.addCase(createExpense.fulfilled, (state, action) => {
            state.expenseStatus = "idle";
            state.error = null;
            state.currentExpenses.unshift(action.payload);
            state.balances = [];
            state.simplified = [];
            state.balancesStatus = "idle";
            state.activity = [];
            state.activityStatus = "idle";
        });
        builder.addCase(createExpense.rejected, (state, action) => {
            state.expenseStatus = "failed";
            state.error = (action.payload as string) ?? "Failed to create expense";
        });

        builder.addCase(addMembers.pending, (state) => {
            state.addMemberStatus = "loading";
            state.error = null;
        });
        builder.addCase(addMembers.fulfilled, (state, action) => {
            state.addMemberStatus = "idle"
            state.currentGroup = action.payload
            const i = state.groups.findIndex((g) => g._id === action.payload._id)
            if (i !== -1) state.groups[i] = action.payload
            state.balances = []
            state.simplified = []
            state.balancesStatus = "idle"
        })
        builder.addCase(addMembers.rejected, (state, action) => {
            state.addMemberStatus = "failed";
            state.error = (action.payload as string) ?? "Failed to add members";
        });

        builder.addCase(fetchGroupBalances.pending, (state) => {
            state.balancesStatus = "loading"
            state.error = null
        })
        builder.addCase(fetchGroupBalances.fulfilled, (state, action) => {
            state.balancesStatus = "idle"
            state.balances = action.payload.balances
            state.simplified = action.payload.simplified
        })
        builder.addCase(fetchGroupBalances.rejected, (state, action) => {
            state.balancesStatus = "failed"
            state.error = (action.payload as string) ?? "Failed to load balances"
        })

        builder.addCase(createSettlement.pending, (state) => {
            state.settleStatus = "loading"
            state.error = null
        })
        builder.addCase(createSettlement.fulfilled, (state) => {
            state.settleStatus = "idle"
            state.activity = []
            state.activityStatus = "idle"
        })
        builder.addCase(createSettlement.rejected, (state, action) => {
            state.settleStatus = "failed"
            state.error = (action.payload as string) ?? "Failed to record settlement"
        })

        builder.addCase(fetchGroupActivity.pending, (state) => {
            state.activityStatus = "loading"
            state.error = null
        })
        builder.addCase(fetchGroupActivity.fulfilled, (state, action) => {
            state.activityStatus = "idle"
            state.activity = action.payload
        })
        builder.addCase(fetchGroupActivity.rejected, (state, action) => {
            state.activityStatus = "failed"
            state.error = (action.payload as string) ?? "Failed to load activity"
        })
    }
});

export default groupsSlice.reducer;
